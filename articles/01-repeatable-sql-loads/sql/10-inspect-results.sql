-- 10 - Read-only inspection of local lab receipts and the current target.
-- Receipts are created by the exercise scripts, not by the production-style load procedure.
-- Capture only sanitized output for publication; no article run is claimed yet.
SELECT ReceiptId, RecordedAt, Scenario, BatchId, Outcome,
       UpdatedRows, InsertedRows, ErrorNumber
FROM article_loads.RunReceipt ORDER BY ReceiptId;

SELECT CustomerId, CustomerName, Email, PlanCode, SubscriptionStatus
FROM article_loads.CustomerCurrent ORDER BY CustomerId;

SELECT @@VERSION AS EngineVersion,
       SERVERPROPERTY('EngineEdition') AS EngineEdition;
