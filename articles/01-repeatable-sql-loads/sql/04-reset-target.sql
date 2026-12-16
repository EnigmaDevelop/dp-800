-- 04 - Restore ONLY the demo target to its original baseline.
-- Intended engine: SQL database in Microsoft Fabric (T-SQL).
-- Article lab only. SQL runtime verification is pending.
-- Use before each failure comparison. Keeps source, procedure and earlier receipts.
-- EXPERIMENT PREPARATION ONLY: this does not roll back the previous committed load.
-- A new transaction replaces the demo target with the saved baseline rows.
-- If this replacement fails, its rollback restores the target as it stood BEFORE reset.
SET NOCOUNT ON;
IF @@TRANCOUNT <> 0
BEGIN
    THROW 51100, 'Use a session without an existing transaction.', 1;
END;
SET IMPLICIT_TRANSACTIONS OFF;

SET XACT_ABORT ON;
-- The four-row check belongs only to this known baseline fixture, not daily load acceptance.
IF (SELECT COUNT(*) FROM article_loads.CustomerBaseline) <> 4
BEGIN
    THROW 51111, 'Baseline fixture is not intact.', 1;
END;
BEGIN TRY
    BEGIN TRANSACTION;
    DELETE FROM article_loads.CustomerCurrent;
    INSERT INTO article_loads.CustomerCurrent (CustomerId, CustomerName, Email, PlanCode, SubscriptionStatus)
    SELECT CustomerId, CustomerName, Email, PlanCode, SubscriptionStatus FROM article_loads.CustomerBaseline;
    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;

SELECT CustomerId, CustomerName, Email, PlanCode, SubscriptionStatus FROM article_loads.CustomerCurrent ORDER BY CustomerId;
