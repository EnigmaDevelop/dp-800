-- 01 - Define the load operation. Run this file as its own batch.
-- Requires 00-setup.sql. CREATE OR ALTER does not execute the load.
-- Single writer, fixed source batch; no propagation of source deletions.
-- @FailAfterUpdate is a deliberately lab-only failure-injection parameter.
CREATE OR ALTER PROCEDURE article_loads.ApplyCustomerBatch
    @BatchId NVARCHAR(30),
    @UpdatedRows INT OUTPUT,
    @InsertedRows INT OUTPUT,
    @FailAfterUpdate BIT = 0
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SET @UpdatedRows = 0;
    SET @InsertedRows = 0;

    IF @@TRANCOUNT <> 0
    BEGIN
        THROW 51100, 'Use a session without an existing transaction.', 1;
    END;
    SET IMPLICIT_TRANSACTIONS OFF;
    IF @BatchId IS NULL OR NOT EXISTS (
        SELECT 1 FROM article_loads.SourceSnapshot WHERE BatchId = @BatchId
    )
    BEGIN
        THROW 51104, 'The requested source batch does not exist.', 1;
    END;

    BEGIN TRY
        BEGIN TRANSACTION;

        UPDATE t
        SET t.CustomerName = s.CustomerName,
            t.Email = s.Email,
            t.PlanCode = s.PlanCode,
            t.SubscriptionStatus = s.SubscriptionStatus
        FROM article_loads.CustomerCurrent AS t
        INNER JOIN article_loads.SourceSnapshot AS s
            ON s.CustomerId = t.CustomerId
           AND s.BatchId = @BatchId
        WHERE t.CustomerName <> s.CustomerName
           OR t.PlanCode <> s.PlanCode
           OR t.SubscriptionStatus <> s.SubscriptionStatus
           OR t.Email <> s.Email
           OR (t.Email IS NULL AND s.Email IS NOT NULL)
           OR (t.Email IS NOT NULL AND s.Email IS NULL);
        SET @UpdatedRows = @@ROWCOUNT;

        IF @FailAfterUpdate = 1
        BEGIN
            THROW 51150, 'Lab failure injected between UPDATE and INSERT.', 1;
        END;

        INSERT INTO article_loads.CustomerCurrent (CustomerId, CustomerName, Email, PlanCode, SubscriptionStatus)
        SELECT s.CustomerId, s.CustomerName, s.Email, s.PlanCode, s.SubscriptionStatus
        FROM article_loads.SourceSnapshot AS s
        WHERE s.BatchId = @BatchId
          AND NOT EXISTS (
              SELECT 1
              FROM article_loads.CustomerCurrent AS t
              WHERE t.CustomerId = s.CustomerId
          );
        SET @InsertedRows = @@ROWCOUNT;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        -- Failed-call output values are not committed-action evidence.
        THROW;
    END CATCH;
END;
