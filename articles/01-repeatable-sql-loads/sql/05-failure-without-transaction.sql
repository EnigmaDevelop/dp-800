-- 05 - Observe a deliberately partial load without an explicit transaction.
-- Intended engine: SQL database in Microsoft Fabric (T-SQL).
-- Article lab only. SQL runtime verification is pending.
-- Run 04-reset-target.sql first. This file intentionally leaves the demo target partially changed.
SET NOCOUNT ON;
IF @@TRANCOUNT <> 0
BEGIN
    THROW 51100, 'Use a session without an existing transaction.', 1;
END;
SET IMPLICIT_TRANSACTIONS OFF;

SET XACT_ABORT ON;
IF EXISTS (
    SELECT CustomerId, CustomerName, Email, PlanCode, SubscriptionStatus FROM article_loads.CustomerCurrent
    EXCEPT
    SELECT CustomerId, CustomerName, Email, PlanCode, SubscriptionStatus FROM article_loads.CustomerBaseline
)
OR EXISTS (
    SELECT CustomerId, CustomerName, Email, PlanCode, SubscriptionStatus FROM article_loads.CustomerBaseline
    EXCEPT
    SELECT CustomerId, CustomerName, Email, PlanCode, SubscriptionStatus FROM article_loads.CustomerCurrent
)
BEGIN
    THROW 51112, 'Expected the original baseline. Run 04-reset-target.sql first.', 1;
END;

DECLARE @BatchId NVARCHAR(30) = N'2025-06-30-nightly';
DECLARE @UpdatedRows INT = 0;
DECLARE @Caught BIT = 0;

BEGIN TRY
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
    THROW 51150, 'Lab failure injected between UPDATE and INSERT.', 1;
    -- INSERT would follow here, but the intentional failure prevents it.
END TRY
BEGIN CATCH
    IF ERROR_NUMBER() <> 51150 THROW;
    SET @Caught = 1;
END CATCH;

IF @Caught <> 1 OR @UpdatedRows <> 2
   OR NOT EXISTS (
       SELECT 1 FROM article_loads.CustomerCurrent
       WHERE CustomerId = 2 AND PlanCode = N'PREMIUM'
   )
   OR NOT EXISTS (
       SELECT 1 FROM article_loads.CustomerCurrent
       WHERE CustomerId = 3 AND SubscriptionStatus = N'CANCELLED' AND Email IS NULL
   )
   OR EXISTS (SELECT 1 FROM article_loads.CustomerCurrent WHERE CustomerId = 4)
BEGIN
    THROW 51113, 'The expected partial state was not observed.', 1;
END;

INSERT INTO article_loads.RunReceipt
    (Scenario, BatchId, Outcome, UpdatedRows, InsertedRows, ErrorNumber)
VALUES
    (N'Failure without transaction', @BatchId, N'Partial state observed', @UpdatedRows, 0, 51150);

SELECT @UpdatedRows AS PersistedUpdates, 0 AS InsertedRows;
SELECT CustomerId, CustomerName, Email, PlanCode, SubscriptionStatus FROM article_loads.CustomerCurrent ORDER BY CustomerId;
