# SQL practice workshop

**Status:** scripts and exercises prepared; setup has not been executed in a live Fabric database. Expected setup counts are assertions, not reported execution results.

Use this workshop to practice previously introduced SQL concepts. Do not add new theory until the current exercise block can be completed independently. All data is synthetic and all email addresses use example.com.

## Setup

1. Open the SQL database query editor and confirm the intended learning database with `SELECT DB_NAME();`.
2. Run [00-setup.sql](00-setup.sql) once. It creates `practice.Customer`, `practice.Ticket` and `practice.TicketMessage` without modifying existing dbo tables.
3. Confirm expected setup counts: **5 customers, 8 tickets, 7 messages**.
4. Inspect each table using `SELECT *` and an explicit primary-key ordering. Read the setup script to inspect keys, nullability, defaults and constraints.

The script deliberately stops if the practice schema exists. It contains no automatic reset or destructive cleanup. If it fails, preserve the exact error and inspect the database before retrying. The schema creation requires suitable database permissions.

Objects use an explicit schema prefix: write `practice.Ticket`, not `dbo.Ticket`. For this exercise, the schema separates the fixture from earlier learning tables.

## How to work

Open 01-workbook.md (local-only study material) and complete only the current block. Write your own SQL in a new query tab; [my-queries.sql](my-queries.sql) provides headings, not solutions.

For each task: predict the result, write the query, execute it, inspect the rows, and explain discrepancies. Keep errors and revisions while learning. Do not request a reference solution before making an attempt.

Submit query text and actual results for review. Review should distinguish syntax errors, business-rule errors and incorrect predictions. Retry a related task independently after feedback.

After the core blocks, use 02-assessment.md (local-only study material) for an original practical assessment. It is separate from the workshop and is not an official Microsoft practice test.

## References

- [Fabric SQL database query editor](https://learn.microsoft.com/en-us/fabric/database/sql/query)
- [CREATE TABLE](https://learn.microsoft.com/en-us/sql/t-sql/statements/create-table-transact-sql)

The Fabric query workflow was checked on 2026-12-14. The setup itself awaits live execution. No performance claims are made.
