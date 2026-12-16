# Lab 01 — Relational foundations

**Status:** initial script prepared; execution in Fabric has not been independently verified.

**Target:** SQL database in Microsoft Fabric. Use a disposable learning database and its SQL database query editor.

## Objective

Create a customer table and explain integer identifiers, Unicode text, nullability and a named primary key. Later exercises will add synthetic records, constraints and related tables.

## Create the first table

1. Confirm the current database with `SELECT DB_NAME() AS DatabaseName;`.
2. Confirm that `dbo.Customer` does not already exist. If it does, inspect it before making changes; do not drop an existing table to force a rerun.
3. Run [01-create-customer.sql](01-create-customer.sql) once.
4. Expected behavior: creation succeeds, and the query returns zero rows with the columns `CustomerId`, `CustomerName` and `Email`.

`INT` stores integer identifiers. `NVARCHAR` stores variable-length Unicode text; its declared length is measured in UTF-16 byte-pairs. `NOT NULL` requires a value, but does not itself reject an empty string. The primary key enforces unique, non-null customer identifiers. This script does not generate identifiers automatically or enforce email uniqueness or format.

## Verification and reruns

The empty result is expected behavior, not captured execution evidence. Record observations only after running the script. A second creation attempt should fail because the object already exists; do not treat this as a reason to delete data.

No cleanup script is included at this stage: retain the table for subsequent exercises.

## References

- [CREATE TABLE — Transact-SQL](https://learn.microsoft.com/en-us/sql/t-sql/statements/create-table-transact-sql)
- [nchar and nvarchar — Transact-SQL](https://learn.microsoft.com/en-us/sql/t-sql/data-types/nchar-and-nvarchar-transact-sql)
- [Query a SQL database in Fabric](https://learn.microsoft.com/en-us/fabric/database/sql/query)

The Fabric query-editor reference was checked on 2026-12-14. Feature-specific references above are provided for follow-up; this scaffold does not claim a completed platform-support audit or executed lab.
