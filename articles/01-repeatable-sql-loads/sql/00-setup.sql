-- 00 - Create and seed the isolated telecom lab.
-- Intended engine: SQL database in Microsoft Fabric (T-SQL).
-- Article lab only. SQL runtime verification is pending.
-- Run once in the learning SQL database. Stops if article_loads already exists.
SET NOCOUNT ON;
IF @@TRANCOUNT <> 0
BEGIN
    THROW 51100, 'Use a session without an existing transaction.', 1;
END;
SET IMPLICIT_TRANSACTIONS OFF;

SET XACT_ABORT ON;

IF SCHEMA_ID(N'article_loads') IS NOT NULL
BEGIN
    THROW 51101, 'article_loads already exists. Do not rerun setup; inspect or use 04-reset-target.sql.', 1;
END;

BEGIN TRY
    BEGIN TRANSACTION;
    EXEC(N'CREATE SCHEMA article_loads');

    CREATE TABLE article_loads.SourceSnapshot (
        BatchId NVARCHAR(30) NOT NULL,
        CustomerId INT NOT NULL,
        CustomerName NVARCHAR(100) NOT NULL,
        Email NVARCHAR(254) NULL,
        PlanCode NVARCHAR(20) NOT NULL,
        SubscriptionStatus NVARCHAR(12) NOT NULL,
        PRIMARY KEY (BatchId, CustomerId)
    );
    CREATE TABLE article_loads.CustomerCurrent (
        CustomerId INT NOT NULL PRIMARY KEY,
        CustomerName NVARCHAR(100) NOT NULL,
        Email NVARCHAR(254) NULL,
        PlanCode NVARCHAR(20) NOT NULL,
        SubscriptionStatus NVARCHAR(12) NOT NULL
    );
    CREATE TABLE article_loads.CustomerBaseline (
        CustomerId INT NOT NULL PRIMARY KEY,
        CustomerName NVARCHAR(100) NOT NULL,
        Email NVARCHAR(254) NULL,
        PlanCode NVARCHAR(20) NOT NULL,
        SubscriptionStatus NVARCHAR(12) NOT NULL
    );
    CREATE TABLE article_loads.RunReceipt (
        ReceiptId INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
        RecordedAt DATETIME2(0) NOT NULL DEFAULT SYSUTCDATETIME(),
        Scenario NVARCHAR(80) NOT NULL,
        BatchId NVARCHAR(30) NOT NULL,
        Outcome NVARCHAR(40) NOT NULL,
        UpdatedRows INT NULL,
        InsertedRows INT NULL,
        ErrorNumber INT NULL
    );

    INSERT INTO article_loads.SourceSnapshot (BatchId, CustomerId, CustomerName, Email, PlanCode, SubscriptionStatus)
    VALUES
    (N'2025-06-30-nightly', 1, N'Ada', N'ada@example.com', N'BASIC', N'ACTIVE'),
    (N'2025-06-30-nightly', 2, N'Ece', N'ece.new@example.com', N'PREMIUM', N'ACTIVE'),
    (N'2025-06-30-nightly', 3, N'Can', NULL, N'STANDARD', N'CANCELLED'),
    (N'2025-06-30-nightly', 4, N'Deniz', N'deniz@example.com', N'STANDARD', N'ACTIVE');

    INSERT INTO article_loads.CustomerBaseline (CustomerId, CustomerName, Email, PlanCode, SubscriptionStatus)
    VALUES
    (1, N'Ada', N'ada@example.com', N'BASIC', N'ACTIVE'),
    (2, N'Ece', N'ece.old@example.com', N'BASIC', N'ACTIVE'),
    (3, N'Can', N'can.old@example.com', N'STANDARD', N'ACTIVE'),
    (99, N'Legacy', N'legacy@example.com', N'BASIC', N'INACTIVE');

    INSERT INTO article_loads.CustomerCurrent (CustomerId, CustomerName, Email, PlanCode, SubscriptionStatus)
    SELECT CustomerId, CustomerName, Email, PlanCode, SubscriptionStatus FROM article_loads.CustomerBaseline;

    IF (SELECT COUNT(*) FROM article_loads.SourceSnapshot) <> 4
        THROW 51102, 'Unexpected source fixture count.', 1;
    IF (SELECT COUNT(*) FROM article_loads.CustomerCurrent) <> 4
        THROW 51103, 'Unexpected target fixture count.', 1;

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;

SELECT BatchId, CustomerId, CustomerName, Email, PlanCode, SubscriptionStatus
FROM article_loads.SourceSnapshot ORDER BY CustomerId;
SELECT CustomerId, CustomerName, Email, PlanCode, SubscriptionStatus
FROM article_loads.CustomerCurrent ORDER BY CustomerId;
