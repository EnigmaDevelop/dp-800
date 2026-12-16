-- 08 - Reconcile the selected source batch with the committed target.
-- Intended engine: SQL database in Microsoft Fabric (T-SQL).
-- Article lab only. SQL runtime verification is pending.
-- Run after a successful apply. These post-commit assertions detect differences; they do not undo a commit.
SET NOCOUNT ON;
IF @@TRANCOUNT <> 0
BEGIN
    THROW 51100, 'Use a session without an existing transaction.', 1;
END;
SET IMPLICIT_TRANSACTIONS OFF;

DECLARE @BatchId NVARCHAR(30) = N'2025-06-30-nightly';

IF NOT EXISTS (SELECT 1 FROM article_loads.SourceSnapshot WHERE BatchId = @BatchId)
    THROW 51118, 'Source batch is absent; an empty comparison would be misleading.', 1;

IF EXISTS (
    SELECT CustomerId, CustomerName, Email, PlanCode, SubscriptionStatus
    FROM article_loads.SourceSnapshot WHERE BatchId = @BatchId
    EXCEPT
    SELECT t.CustomerId, t.CustomerName, t.Email, t.PlanCode, t.SubscriptionStatus
    FROM article_loads.CustomerCurrent AS t
    INNER JOIN article_loads.SourceSnapshot AS s
        ON s.CustomerId = t.CustomerId AND s.BatchId = @BatchId
)
OR EXISTS (
    SELECT t.CustomerId, t.CustomerName, t.Email, t.PlanCode, t.SubscriptionStatus
    FROM article_loads.CustomerCurrent AS t
    INNER JOIN article_loads.SourceSnapshot AS s
        ON s.CustomerId = t.CustomerId AND s.BatchId = @BatchId
    EXCEPT
    SELECT CustomerId, CustomerName, Email, PlanCode, SubscriptionStatus
    FROM article_loads.SourceSnapshot WHERE BatchId = @BatchId
)
BEGIN
    THROW 51120, 'Source-key-scope content reconciliation failed.', 1;
END;

IF (SELECT COUNT(*) FROM article_loads.CustomerCurrent AS t
    INNER JOIN article_loads.SourceSnapshot AS s
        ON s.CustomerId = t.CustomerId AND s.BatchId = @BatchId)
   <> (SELECT COUNT(*) FROM article_loads.SourceSnapshot WHERE BatchId = @BatchId)
BEGIN
    THROW 51121, 'Source-key-scope row counts differ.', 1;
END;

-- Both result sets below should be empty.
SELECT CustomerId, CustomerName, Email, PlanCode, SubscriptionStatus
FROM article_loads.SourceSnapshot WHERE BatchId = @BatchId
EXCEPT
SELECT t.CustomerId, t.CustomerName, t.Email, t.PlanCode, t.SubscriptionStatus
FROM article_loads.CustomerCurrent AS t
INNER JOIN article_loads.SourceSnapshot AS s
    ON s.CustomerId = t.CustomerId AND s.BatchId = @BatchId;

SELECT t.CustomerId, t.CustomerName, t.Email, t.PlanCode, t.SubscriptionStatus
FROM article_loads.CustomerCurrent AS t
INNER JOIN article_loads.SourceSnapshot AS s
    ON s.CustomerId = t.CustomerId AND s.BatchId = @BatchId
EXCEPT
SELECT CustomerId, CustomerName, Email, PlanCode, SubscriptionStatus
FROM article_loads.SourceSnapshot WHERE BatchId = @BatchId;

-- Actual observed counts. Compare source and target within batch scope;
-- the whole target can legitimately contain additional customers.
SELECT
    (SELECT COUNT(*) FROM article_loads.SourceSnapshot WHERE BatchId = @BatchId) AS SourceRows,
    (SELECT COUNT(*) FROM article_loads.CustomerCurrent AS t
     INNER JOIN article_loads.SourceSnapshot AS s
         ON s.CustomerId = t.CustomerId AND s.BatchId = @BatchId) AS TargetRowsInScope,
    (SELECT COUNT(*) FROM article_loads.CustomerCurrent) AS TargetTotalRows;

INSERT INTO article_loads.RunReceipt (Scenario, BatchId, Outcome)
VALUES (N'Source-scope reconciliation', @BatchId, N'Reconciled');
