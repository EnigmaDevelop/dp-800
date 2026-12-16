-- 06 - Observe rollback when the same interruption is inside the procedure transaction.
-- Intended engine: SQL database in Microsoft Fabric (T-SQL).
-- Article lab only. SQL runtime verification is pending.
-- Run 04-reset-target.sql first. An expected lab error is caught so state can be inspected.
SET NOCOUNT ON;
IF @@TRANCOUNT <> 0
BEGIN
    THROW 51100, 'Use a session without an existing transaction.', 1;
END;
SET IMPLICIT_TRANSACTIONS OFF;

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
    THROW 51114, 'Expected the original baseline. Run 04-reset-target.sql first.', 1;
END;

DECLARE @BatchId NVARCHAR(30) = N'2025-06-30-nightly';
DECLARE @UpdatedRows INT;
DECLARE @InsertedRows INT;
DECLARE @Caught BIT = 0;

BEGIN TRY
    EXEC article_loads.ApplyCustomerBatch
        @BatchId = @BatchId,
        @UpdatedRows = @UpdatedRows OUTPUT,
        @InsertedRows = @InsertedRows OUTPUT,
        @FailAfterUpdate = 1;
END TRY
BEGIN CATCH
    IF ERROR_NUMBER() <> 51150 THROW;
    SET @Caught = 1;
END CATCH;

IF @Caught <> 1
BEGIN
    THROW 51115, 'The expected injected error was not observed.', 1;
END;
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
    THROW 51116, 'The target does not match the original baseline after rollback.', 1;
END;
IF @@TRANCOUNT <> 0
BEGIN
    THROW 51117, 'An unexpected open transaction remains.', 1;
END;

INSERT INTO article_loads.RunReceipt
    (Scenario, BatchId, Outcome, UpdatedRows, InsertedRows, ErrorNumber)
VALUES
    (N'Failure with transaction', @BatchId, N'Baseline restored', NULL, NULL, 51150);

-- Rolled-back attempted counts are intentionally not reported as committed writes.
SELECT N'Baseline restored' AS Observation, @@TRANCOUNT AS OpenTransactions;
SELECT CustomerId, CustomerName, Email, PlanCode, SubscriptionStatus FROM article_loads.CustomerCurrent ORDER BY CustomerId;
