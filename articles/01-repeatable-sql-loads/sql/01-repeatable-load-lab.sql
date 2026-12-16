-- Repeatable SQL loads: single-session teaching experiment.
-- LEGACY customer/email-only variant. The active telecom article uses the modular
-- 00-setup.sql through 10-inspect-results.sql sequence documented in README.md.
-- Do not mix this file's #Article* objects with article_loads demo objects.
-- Intended target: SQL database in Microsoft Fabric.
-- No SQL runtime verification has been performed for this article package yet.
-- All data is synthetic. Only this script's #Article* temporary tables are reset.
-- Run the complete file together, in one session, without an ambient transaction.
-- Fixed source batch, unique source/target keys, one writer; no delete propagation.
-- Deliberate errors 51001 are caught. Assertion errors abort the experiment.
SET NOCOUNT ON;
SET XACT_ABORT ON;
IF @@TRANCOUNT <> 0
BEGIN
    THROW 51000, 'Use a session without an existing transaction.', 1;
END;

-- Make the non-transactional contrast explicitly use autocommit.
SET IMPLICIT_TRANSACTIONS OFF;

DROP TABLE IF EXISTS #ArticleEvidence;
DROP TABLE IF EXISTS #ArticleBaseline;
DROP TABLE IF EXISTS #ArticleTarget;
DROP TABLE IF EXISTS #ArticleSource;

CREATE TABLE #ArticleSource (
    CustomerId INT NOT NULL PRIMARY KEY,
    CustomerName NVARCHAR(100) NOT NULL,
    Email NVARCHAR(254) NULL
);
CREATE TABLE #ArticleTarget (
    CustomerId INT NOT NULL PRIMARY KEY,
    CustomerName NVARCHAR(100) NOT NULL,
    Email NVARCHAR(254) NULL
);
CREATE TABLE #ArticleEvidence (
    ScenarioNo INT NOT NULL PRIMARY KEY,
    Scenario NVARCHAR(100) NOT NULL,
    UpdatedRows INT NULL,
    InsertedRows INT NULL,
    Observation NVARCHAR(250) NOT NULL
);
INSERT INTO #ArticleSource (CustomerId, CustomerName, Email)
VALUES
    (1, N'Ada', N'ada@example.com'),
    (2, N'Ece', N'ece.new@example.com'),
    (3, N'Can', NULL),
    (4, N'Deniz', N'deniz@example.com');
INSERT INTO #ArticleTarget (CustomerId, CustomerName, Email)
VALUES
    (1, N'Ada', N'ada@example.com'),
    (2, N'Ece', N'ece.old@example.com'),
    (3, N'Can', N'can.old@example.com'),
    (99, N'Legacy', N'legacy@example.com');

SELECT CustomerId, CustomerName, Email
INTO #ArticleBaseline
FROM #ArticleTarget;

DECLARE @UpdatedRows INT = 0;
DECLARE @InsertedRows INT = 0;
DECLARE @CaughtExpectedFailure BIT = 0;

-- 1. Apply changed rows and missing keys. Expected: 2 updates, 1 insert.
UPDATE t
SET t.CustomerName = s.CustomerName,
    t.Email = s.Email
FROM #ArticleTarget AS t
INNER JOIN #ArticleSource AS s
    ON s.CustomerId = t.CustomerId
WHERE t.CustomerName <> s.CustomerName
   OR t.Email <> s.Email
   OR (t.Email IS NULL AND s.Email IS NOT NULL)
   OR (t.Email IS NOT NULL AND s.Email IS NULL);
SET @UpdatedRows = @@ROWCOUNT;
INSERT INTO #ArticleTarget (CustomerId, CustomerName, Email)
SELECT s.CustomerId, s.CustomerName, s.Email
FROM #ArticleSource AS s
WHERE NOT EXISTS (
    SELECT 1
    FROM #ArticleTarget AS t
    WHERE t.CustomerId = s.CustomerId
);
SET @InsertedRows = @@ROWCOUNT;
IF @UpdatedRows <> 2 OR @InsertedRows <> 1
    THROW 51010, 'Unexpected initial action counts.', 1;
-- Compare only the source-key population; target-only row 99 is retained.
IF EXISTS (
    SELECT CustomerId, CustomerName, Email FROM #ArticleSource
    EXCEPT
    SELECT t.CustomerId, t.CustomerName, t.Email
    FROM #ArticleTarget AS t
    INNER JOIN #ArticleSource AS s ON s.CustomerId = t.CustomerId
)
OR EXISTS (
    SELECT t.CustomerId, t.CustomerName, t.Email
    FROM #ArticleTarget AS t
    INNER JOIN #ArticleSource AS s ON s.CustomerId = t.CustomerId
    EXCEPT
    SELECT CustomerId, CustomerName, Email FROM #ArticleSource
)
BEGIN
    THROW 51020, 'Source-scope content reconciliation failed.', 1;
END;
IF (SELECT COUNT(*) FROM #ArticleTarget AS t
    INNER JOIN #ArticleSource AS s ON s.CustomerId = t.CustomerId)
   <> (SELECT COUNT(*) FROM #ArticleSource)
BEGIN
    THROW 51021, 'Source-scope row counts differ.', 1;
END;
IF NOT EXISTS (
    SELECT 1 FROM #ArticleTarget
    WHERE CustomerId = 99 AND CustomerName = N'Legacy'
      AND Email = N'legacy@example.com'
)
BEGIN
    THROW 51022, 'Target-only retention rule failed.', 1;
END;
INSERT INTO #ArticleEvidence VALUES
    (1, N'Initial apply', @UpdatedRows, @InsertedRows,
     N'Content/count assertions passed; target-only key 99 retained.');

-- 2. Replay the identical batch. Expected: 0 updates, 0 inserts.
UPDATE t
SET t.CustomerName = s.CustomerName,
    t.Email = s.Email
FROM #ArticleTarget AS t
INNER JOIN #ArticleSource AS s
    ON s.CustomerId = t.CustomerId
WHERE t.CustomerName <> s.CustomerName
   OR t.Email <> s.Email
   OR (t.Email IS NULL AND s.Email IS NOT NULL)
   OR (t.Email IS NOT NULL AND s.Email IS NULL);
SET @UpdatedRows = @@ROWCOUNT;
INSERT INTO #ArticleTarget (CustomerId, CustomerName, Email)
SELECT s.CustomerId, s.CustomerName, s.Email
FROM #ArticleSource AS s
WHERE NOT EXISTS (
    SELECT 1
    FROM #ArticleTarget AS t
    WHERE t.CustomerId = s.CustomerId
);
SET @InsertedRows = @@ROWCOUNT;
IF @UpdatedRows <> 0 OR @InsertedRows <> 0
    THROW 51011, 'Identical replay produced write actions.', 1;
-- Compare only the source-key population; target-only row 99 is retained.
IF EXISTS (
    SELECT CustomerId, CustomerName, Email FROM #ArticleSource
    EXCEPT
    SELECT t.CustomerId, t.CustomerName, t.Email
    FROM #ArticleTarget AS t
    INNER JOIN #ArticleSource AS s ON s.CustomerId = t.CustomerId
)
OR EXISTS (
    SELECT t.CustomerId, t.CustomerName, t.Email
    FROM #ArticleTarget AS t
    INNER JOIN #ArticleSource AS s ON s.CustomerId = t.CustomerId
    EXCEPT
    SELECT CustomerId, CustomerName, Email FROM #ArticleSource
)
BEGIN
    THROW 51020, 'Source-scope content reconciliation failed.', 1;
END;
IF (SELECT COUNT(*) FROM #ArticleTarget AS t
    INNER JOIN #ArticleSource AS s ON s.CustomerId = t.CustomerId)
   <> (SELECT COUNT(*) FROM #ArticleSource)
BEGIN
    THROW 51021, 'Source-scope row counts differ.', 1;
END;
IF NOT EXISTS (
    SELECT 1 FROM #ArticleTarget
    WHERE CustomerId = 99 AND CustomerName = N'Legacy'
      AND Email = N'legacy@example.com'
)
BEGIN
    THROW 51022, 'Target-only retention rule failed.', 1;
END;
INSERT INTO #ArticleEvidence VALUES
    (2, N'Identical replay', @UpdatedRows, @InsertedRows,
     N'No row writes in this changed-only implementation.');

-- 3. Reject an ambiguous batch key instead of silently deduplicating it.
BEGIN TRY
    INSERT INTO #ArticleSource (CustomerId, CustomerName, Email)
    VALUES (1, N'Duplicate', NULL);
END TRY
BEGIN CATCH
    IF ERROR_NUMBER() NOT IN (2601, 2627)
        THROW;
    SET @CaughtExpectedFailure = 1;
END CATCH;
IF @CaughtExpectedFailure <> 1 OR
   (SELECT COUNT(*) FROM #ArticleSource) <> 4
    THROW 51012, 'Duplicate-source-key rejection was not observed.', 1;
INSERT INTO #ArticleEvidence VALUES
    (3, N'Duplicate input key', NULL, NULL,
     N'Unique key rejected the extra source row; source batch remains four rows.');

-- 4. Autocommit failure between actions leaves a partial target.
DELETE FROM #ArticleTarget;
INSERT INTO #ArticleTarget (CustomerId, CustomerName, Email)
SELECT CustomerId, CustomerName, Email
FROM #ArticleBaseline;
SET @CaughtExpectedFailure = 0;
SET @UpdatedRows = 0;
SET @InsertedRows = 0;
BEGIN TRY
    UPDATE t
    SET t.CustomerName = s.CustomerName,
        t.Email = s.Email
    FROM #ArticleTarget AS t
    INNER JOIN #ArticleSource AS s
        ON s.CustomerId = t.CustomerId
    WHERE t.CustomerName <> s.CustomerName
       OR t.Email <> s.Email
       OR (t.Email IS NULL AND s.Email IS NOT NULL)
       OR (t.Email IS NOT NULL AND s.Email IS NULL);
    SET @UpdatedRows = @@ROWCOUNT;
    THROW 51001, 'Injected failure between UPDATE and INSERT.', 1;
    -- The INSERT would belong here, but this deliberate failure prevents it.
END TRY
BEGIN CATCH
    IF ERROR_NUMBER() <> 51001
        THROW;
    SET @CaughtExpectedFailure = 1;
END CATCH;
IF @CaughtExpectedFailure <> 1
   OR NOT EXISTS (SELECT 1 FROM #ArticleTarget
                  WHERE CustomerId = 2 AND Email = N'ece.new@example.com')
   OR EXISTS (SELECT 1 FROM #ArticleTarget WHERE CustomerId = 4)
    THROW 51013, 'Expected autocommit partial state was not observed.', 1;
INSERT INTO #ArticleEvidence VALUES
    (4, N'Failure without transaction', @UpdatedRows, 0,
     N'Updates persisted; missing key 4 was not inserted. Partial state is intentional here.');

-- 5. The same failure inside one explicit transaction restores baseline.
DELETE FROM #ArticleTarget;
INSERT INTO #ArticleTarget (CustomerId, CustomerName, Email)
SELECT CustomerId, CustomerName, Email
FROM #ArticleBaseline;
SET @CaughtExpectedFailure = 0;
BEGIN TRY
    BEGIN TRANSACTION;
    UPDATE t
    SET t.CustomerName = s.CustomerName,
        t.Email = s.Email
    FROM #ArticleTarget AS t
    INNER JOIN #ArticleSource AS s
        ON s.CustomerId = t.CustomerId
    WHERE t.CustomerName <> s.CustomerName
       OR t.Email <> s.Email
       OR (t.Email IS NULL AND s.Email IS NOT NULL)
       OR (t.Email IS NOT NULL AND s.Email IS NULL);
    SET @UpdatedRows = @@ROWCOUNT;
    THROW 51001, 'Injected failure between UPDATE and INSERT.', 1;
    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;
    IF ERROR_NUMBER() <> 51001
        THROW;
    SET @CaughtExpectedFailure = 1;
END CATCH;
IF @CaughtExpectedFailure <> 1
    THROW 51014, 'Expected transactional failure was not caught.', 1;
IF EXISTS (
    SELECT CustomerId, CustomerName, Email FROM #ArticleTarget
    EXCEPT
    SELECT CustomerId, CustomerName, Email FROM #ArticleBaseline
)
OR EXISTS (
    SELECT CustomerId, CustomerName, Email FROM #ArticleBaseline
    EXCEPT
    SELECT CustomerId, CustomerName, Email FROM #ArticleTarget
)
BEGIN
    THROW 51023, 'Rollback did not restore the baseline.', 1;
END;
INSERT INTO #ArticleEvidence VALUES
    (5, N'Failure with transaction', NULL, NULL,
     N'Baseline restored. Rolled-back attempted row counts are not committed-load counts.');

-- 6. Atomic successful apply. This is still a single-writer experiment.
BEGIN TRY
    BEGIN TRANSACTION;
    UPDATE t
    SET t.CustomerName = s.CustomerName,
        t.Email = s.Email
    FROM #ArticleTarget AS t
    INNER JOIN #ArticleSource AS s
        ON s.CustomerId = t.CustomerId
    WHERE t.CustomerName <> s.CustomerName
       OR t.Email <> s.Email
       OR (t.Email IS NULL AND s.Email IS NOT NULL)
       OR (t.Email IS NOT NULL AND s.Email IS NULL);
    SET @UpdatedRows = @@ROWCOUNT;
    INSERT INTO #ArticleTarget (CustomerId, CustomerName, Email)
    SELECT s.CustomerId, s.CustomerName, s.Email
    FROM #ArticleSource AS s
    WHERE NOT EXISTS (
        SELECT 1
        FROM #ArticleTarget AS t
        WHERE t.CustomerId = s.CustomerId
    );
    SET @InsertedRows = @@ROWCOUNT;
    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;
    THROW;
END CATCH;
IF @UpdatedRows <> 2 OR @InsertedRows <> 1
    THROW 51015, 'Unexpected atomic apply counts.', 1;
-- Compare only the source-key population; target-only row 99 is retained.
IF EXISTS (
    SELECT CustomerId, CustomerName, Email FROM #ArticleSource
    EXCEPT
    SELECT t.CustomerId, t.CustomerName, t.Email
    FROM #ArticleTarget AS t
    INNER JOIN #ArticleSource AS s ON s.CustomerId = t.CustomerId
)
OR EXISTS (
    SELECT t.CustomerId, t.CustomerName, t.Email
    FROM #ArticleTarget AS t
    INNER JOIN #ArticleSource AS s ON s.CustomerId = t.CustomerId
    EXCEPT
    SELECT CustomerId, CustomerName, Email FROM #ArticleSource
)
BEGIN
    THROW 51020, 'Source-scope content reconciliation failed.', 1;
END;
IF (SELECT COUNT(*) FROM #ArticleTarget AS t
    INNER JOIN #ArticleSource AS s ON s.CustomerId = t.CustomerId)
   <> (SELECT COUNT(*) FROM #ArticleSource)
BEGIN
    THROW 51021, 'Source-scope row counts differ.', 1;
END;
IF NOT EXISTS (
    SELECT 1 FROM #ArticleTarget
    WHERE CustomerId = 99 AND CustomerName = N'Legacy'
      AND Email = N'legacy@example.com'
)
BEGIN
    THROW 51022, 'Target-only retention rule failed.', 1;
END;
INSERT INTO #ArticleEvidence VALUES
    (6, N'Atomic successful apply', @UpdatedRows, @InsertedRows,
     N'Both actions committed and source-scope reconciliation passed.');

-- 7. Replay the atomic apply. Expected: 0 and 0.
BEGIN TRY
    BEGIN TRANSACTION;
    UPDATE t
    SET t.CustomerName = s.CustomerName,
        t.Email = s.Email
    FROM #ArticleTarget AS t
    INNER JOIN #ArticleSource AS s
        ON s.CustomerId = t.CustomerId
    WHERE t.CustomerName <> s.CustomerName
       OR t.Email <> s.Email
       OR (t.Email IS NULL AND s.Email IS NOT NULL)
       OR (t.Email IS NOT NULL AND s.Email IS NULL);
    SET @UpdatedRows = @@ROWCOUNT;
    INSERT INTO #ArticleTarget (CustomerId, CustomerName, Email)
    SELECT s.CustomerId, s.CustomerName, s.Email
    FROM #ArticleSource AS s
    WHERE NOT EXISTS (
        SELECT 1
        FROM #ArticleTarget AS t
        WHERE t.CustomerId = s.CustomerId
    );
    SET @InsertedRows = @@ROWCOUNT;
    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;
    THROW;
END CATCH;
IF @UpdatedRows <> 0 OR @InsertedRows <> 0
    THROW 51016, 'Atomic replay produced write actions.', 1;
-- Compare only the source-key population; target-only row 99 is retained.
IF EXISTS (
    SELECT CustomerId, CustomerName, Email FROM #ArticleSource
    EXCEPT
    SELECT t.CustomerId, t.CustomerName, t.Email
    FROM #ArticleTarget AS t
    INNER JOIN #ArticleSource AS s ON s.CustomerId = t.CustomerId
)
OR EXISTS (
    SELECT t.CustomerId, t.CustomerName, t.Email
    FROM #ArticleTarget AS t
    INNER JOIN #ArticleSource AS s ON s.CustomerId = t.CustomerId
    EXCEPT
    SELECT CustomerId, CustomerName, Email FROM #ArticleSource
)
BEGIN
    THROW 51020, 'Source-scope content reconciliation failed.', 1;
END;
IF (SELECT COUNT(*) FROM #ArticleTarget AS t
    INNER JOIN #ArticleSource AS s ON s.CustomerId = t.CustomerId)
   <> (SELECT COUNT(*) FROM #ArticleSource)
BEGIN
    THROW 51021, 'Source-scope row counts differ.', 1;
END;
IF NOT EXISTS (
    SELECT 1 FROM #ArticleTarget
    WHERE CustomerId = 99 AND CustomerName = N'Legacy'
      AND Email = N'legacy@example.com'
)
BEGIN
    THROW 51022, 'Target-only retention rule failed.', 1;
END;
IF (SELECT COUNT(*) FROM #ArticleTarget) <> 5
    THROW 51017, 'Final target count must be five, including retained key 99.', 1;
INSERT INTO #ArticleEvidence VALUES
    (7, N'Atomic identical replay', @UpdatedRows, @InsertedRows,
     N'No writes; reconciled target contains five rows including target-only key 99.');

SELECT ScenarioNo, Scenario, UpdatedRows, InsertedRows, Observation
FROM #ArticleEvidence ORDER BY ScenarioNo;
SELECT CustomerId, CustomerName, Email
FROM #ArticleTarget ORDER BY CustomerId;

-- Capture these locally when recording runtime evidence; sanitize before publication.
SELECT @@VERSION AS EngineVersion,
       SERVERPROPERTY('EngineEdition') AS EngineEdition;
