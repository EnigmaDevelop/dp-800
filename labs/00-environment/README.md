# Lab 00 — Environment and SQL orientation

**Status:** ready for a guided walkthrough; not executed in a tenant.

**Objective:** identify the target SQL surface and understand the basic relational vocabulary before writing schema-changing statements.

**Requirements:** access to a Fabric trial and permission to inspect a workspace. No API keys, paid model endpoint, or additional paid capacity is required for the inspection exercise.

## Inspect the environment

1. Open Fabric and inspect the trial status and remaining duration. See the [official trial guide](https://learn.microsoft.com/en-us/fabric/fundamentals/fabric-trial).
2. Inspect the workspace type and confirm whether it is assigned to the trial capacity.
3. Find the SQL Database item type in the creation interface. Distinguish it from Warehouse and the SQL analytics endpoint of a Lakehouse. Do not assume these expose the same write operations or features.
4. Record locally whether the SQL Database item type is available. If it is unavailable, capture the exact non-sensitive message for troubleshooting rather than guessing the cause.

No cloud objects are created by these instructions. Provisioning and schema scripts belong to the next guided lab after the environment is identified. Never copy tenant IDs, connection strings, tokens or account screenshots into public evidence.

## First concepts

A table represents one kind of entity; a row represents one instance. A column defines an attribute and its data type. A primary key identifies a row uniquely; a foreign key expresses a checked relationship to another key. SQL is used to describe the result requested from the database.

Consider this illustrative table, not yet created in a database:

| TicketId | Subject | Priority |
| --- | --- | --- |
| 1 | Cannot sign in | High |
| 2 | Update billing address | Low |
| 3 | Payment declined | High |

```sql
SELECT TicketId, Subject
FROM dbo.Ticket
WHERE Priority = 'High'
ORDER BY TicketId;
```

The query selects two columns, keeps high-priority rows, and orders the result by identifier. Expected rows are tickets 1 and 3. This example is for reasoning; running it requires a later setup script that creates and seeds `dbo.Ticket`.

## Explain before advancing

1. Why is `TicketId` a safer candidate key than `Subject`?
2. How does `WHERE` change the rows, and how does `SELECT` change the columns?
3. What ordering can a reader rely on if `ORDER BY` is removed?
4. What additional table could represent multiple messages belonging to one ticket?

**Completion:** explain the query in your own words and identify the intended Fabric item. Keep unanswered questions as teaching inputs; no score or successful tenant validation is implied.
