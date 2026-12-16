-- Target: SQL database in Microsoft Fabric.
-- Run in the learning database. This creates a separate practice schema.
-- No existing dbo tables are changed or deleted.
-- Prepared for execution; not yet verified against a live Fabric database.
SET NOCOUNT ON;
SET XACT_ABORT ON;

-- Stop on rerun rather than overwrite work.
IF SCHEMA_ID(N'practice') IS NOT NULL
BEGIN
    THROW 50100, N'The practice schema already exists. Inspect it before rerunning setup.', 1;
END;

BEGIN TRY
    BEGIN TRANSACTION;

    EXEC(N'CREATE SCHEMA practice');

    CREATE TABLE practice.Customer (
        CustomerId INT NOT NULL CONSTRAINT PK_PracticeCustomer PRIMARY KEY,
        CustomerName NVARCHAR(100) NOT NULL,
        Email NVARCHAR(254) NULL,
        IsActive BIT NOT NULL CONSTRAINT DF_PracticeCustomer_IsActive DEFAULT (1),
        CONSTRAINT CK_PracticeCustomer_Name CHECK (LEN(TRIM(CustomerName)) > 0)
    );

    CREATE TABLE practice.Ticket (
        TicketId INT NOT NULL CONSTRAINT PK_PracticeTicket PRIMARY KEY,
        CustomerId INT NOT NULL,
        Subject NVARCHAR(200) NOT NULL,
        Priority NVARCHAR(10) NULL,
        CreatedAt DATETIME2(0) NOT NULL,
        CONSTRAINT FK_PracticeTicket_Customer FOREIGN KEY (CustomerId)
            REFERENCES practice.Customer (CustomerId),
        CONSTRAINT CK_PracticeTicket_Subject CHECK (LEN(TRIM(Subject)) > 0)
    );

    CREATE TABLE practice.TicketMessage (
        MessageId INT IDENTITY(1, 1) NOT NULL CONSTRAINT PK_PracticeMessage PRIMARY KEY,
        TicketId INT NOT NULL,
        Body NVARCHAR(500) NOT NULL,
        CONSTRAINT FK_PracticeMessage_Ticket FOREIGN KEY (TicketId)
            REFERENCES practice.Ticket (TicketId)
    );

    INSERT INTO practice.Customer (CustomerId, CustomerName, Email, IsActive)
    VALUES
        (10, N'Ada', N'ada@example.com', 1),
        (20, N'Ece', NULL, 1),
        (30, N'Can', NULL, 1),
        (40, N'Deniz', N'deniz@example.com', 0),
        (50, N'Selin', N'selin@example.com', 1);

    INSERT INTO practice.Ticket (TicketId, CustomerId, Subject, Priority, CreatedAt)
    VALUES
        (101, 10, N'Cannot sign in', N'High', '2026-01-10T09:00:00'),
        (102, 10, N'Payment declined', N'High', '2026-01-10T09:00:00'),
        (103, 10, N'Update profile', N'Low', '2026-01-10T11:30:00'),
        (104, 20, N'Change address', N'Low', '2026-01-10T10:00:00'),
        (105, 20, N'Invoice question', NULL, '2026-01-11T10:00:00'),
        (106, 40, N'Account locked', N'High', '2026-01-12T08:00:00'),
        (107, 40, N'Export request', NULL, '2026-01-12T08:00:00'),
        (108, 50, N'Plan information', NULL, '2026-01-13T15:00:00');

    INSERT INTO practice.TicketMessage (TicketId, Body)
    VALUES
        (101, N'I cannot access my account.'),
        (101, N'Please try resetting your password.'),
        (102, N'The payment did not complete.'),
        (104, N'Please update the delivery address.'),
        (106, N'The account is locked.'),
        (106, N'We are investigating the issue.'),
        (108, N'Which plan includes exports?');

    IF (SELECT COUNT(*) FROM practice.Customer) <> 5
        THROW 50101, N'Unexpected customer count.', 1;
    IF (SELECT COUNT(*) FROM practice.Ticket) <> 8
        THROW 50102, N'Unexpected ticket count.', 1;
    IF (SELECT COUNT(*) FROM practice.TicketMessage) <> 7
        THROW 50103, N'Unexpected message count.', 1;

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;
    THROW;
END CATCH;

SELECT N'Customer' AS TableName, COUNT(*) AS RecordCount FROM practice.Customer
UNION ALL
SELECT N'Ticket', COUNT(*) FROM practice.Ticket
UNION ALL
SELECT N'TicketMessage', COUNT(*) FROM practice.TicketMessage;
