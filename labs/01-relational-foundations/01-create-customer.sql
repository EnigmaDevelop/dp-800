-- Target: SQL database in Microsoft Fabric.
-- Prerequisite: an empty lab database with no dbo.Customer table.
-- Run once. Re-running after success is expected to report an existing object.
-- This script creates a table; it does not insert or remove data.

CREATE TABLE dbo.Customer (
    CustomerId INT NOT NULL,
    CustomerName NVARCHAR(100) NOT NULL,
    Email NVARCHAR(254) NULL,
    CONSTRAINT PK_Customer PRIMARY KEY (CustomerId)
);

-- Expected after successful creation: zero rows and three result columns.
SELECT CustomerId, CustomerName, Email
FROM dbo.Customer;
