-- CONTROLLED EXPERIMENT ONLY.
-- CustomerBaseline is a setup fixture, not a general production run manifest.
-- Check that baseline rows outside the selected batch were preserved unchanged.
-- No hard-coded customer ID or expected daily action count is required.
SET NOCOUNT ON;
DECLARE @BatchId NVARCHAR(30) = N'2025-06-30-nightly';

IF NOT EXISTS (
    SELECT 1 FROM article_loads.SourceSnapshot WHERE BatchId = @BatchId
)
BEGIN
    THROW 51118, 'The selected source batch is absent.', 1;
END;

IF EXISTS (
    SELECT b.CustomerId, b.CustomerName, b.Email, b.PlanCode, b.SubscriptionStatus
    FROM article_loads.CustomerBaseline AS b
    WHERE NOT EXISTS (
        SELECT 1 FROM article_loads.SourceSnapshot AS s
        WHERE s.BatchId = @BatchId AND s.CustomerId = b.CustomerId
    )
    EXCEPT
    SELECT t.CustomerId, t.CustomerName, t.Email, t.PlanCode, t.SubscriptionStatus
    FROM article_loads.CustomerCurrent AS t
)
BEGIN
    THROW 51122, 'A baseline target-only row was removed or changed.', 1;
END;

SELECT N'Baseline target-only rows preserved' AS ExperimentObservation;
