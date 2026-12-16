-- 07 - Apply the selected batch after interruption and record actual action counts.
-- Intended engine: SQL database in Microsoft Fabric (T-SQL).
-- Article lab only. SQL runtime verification is pending.
-- Run after the prerequisites in sql/README.md. Does not reset the target.
SET NOCOUNT ON;
IF @@TRANCOUNT <> 0
BEGIN
    THROW 51100, 'Use a session without an existing transaction.', 1;
END;
SET IMPLICIT_TRANSACTIONS OFF;

DECLARE @BatchId NVARCHAR(30) = N'2025-06-30-nightly';
DECLARE @UpdatedRows INT;
DECLARE @InsertedRows INT;

EXEC article_loads.ApplyCustomerBatch
    @BatchId = @BatchId,
    @UpdatedRows = @UpdatedRows OUTPUT,
    @InsertedRows = @InsertedRows OUTPUT;

INSERT INTO article_loads.RunReceipt
    (Scenario, BatchId, Outcome, UpdatedRows, InsertedRows)
VALUES (N'Recovery apply', @BatchId, N'Committed', @UpdatedRows, @InsertedRows);

SELECT @UpdatedRows AS UpdatedRows, @InsertedRows AS InsertedRows;
SELECT CustomerId, CustomerName, Email, PlanCode, SubscriptionStatus FROM article_loads.CustomerCurrent ORDER BY CustomerId;
