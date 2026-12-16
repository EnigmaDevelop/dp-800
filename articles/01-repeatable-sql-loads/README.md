# Repeatable SQL Loads — Telecom Lab

A small T-SQL experiment in **Fabric SQL Database** covering changed-row upserts, same-batch replay, transactional failure handling and source–target reconciliation.

This GitHub package contains executable SQL and README documentation. Article manuscripts, publication visuals, editorial planning and private study notes remain local.

## Run the experiment

Use the [step-by-step SQL runbook](sql/README.md). It documents setup, procedure creation, first apply, replay, reset points, failure injection, recovery and reconciliation. Execute one file at a time in a learning database. Existing workshop schemas are not modified.

## Data contract

- The isolated `article_loads` schema stores synthetic data. No real operator or customer data is used.
- `SourceSnapshot` identifies one row per `(BatchId, CustomerId)`; `CustomerCurrent` stores one current row per customer.
- Tracked fields are CustomerName, Email, PlanCode and SubscriptionStatus. Email may be NULL.
- The selected batch is fixed throughout the experiment, and one writer is assumed.
- Existing customers are updated only when tracked values differ; missing customer keys are inserted.
- Target-only customers are retained. Absence from the source does not imply cancellation or deletion; cancellation is an explicit source status.
- `CustomerBaseline` supports controlled resets. Resetting replaces the experiment target in a new transaction; it does not roll back a previously committed load.
- `RunReceipt` is exercise metadata written by the caller scripts, not a production audit service.

The fixture represents one current subscription per customer. A multi-line telecom model needs a different grain and key. Source extraction, scheduling, history tracking, concurrent writers and out-of-order batches are outside this lab.

## Observed functional outcomes

Supplied result captures documented these six core outcomes:

| Scenario | Outcome | Updates | Inserts |
| --- | --- | ---: | ---: |
| First apply | Committed | 2 | 1 |
| Identical replay | Committed | 0 | 0 |
| Failure without a transaction | Partial state persisted | 2 | 0 |
| Failure with a transaction | Baseline restored; open transactions 0 | NULL | NULL |
| Recovery apply | Committed | 2 | 1 |
| Source-scope reconciliation | Passed | NULL | NULL |

Both injected failures used error 51150. Reconciliation reported source rows 4, target rows within source scope 4, and total target rows 5. The additional target-only customer was retained deliberately.

Counts describe this fixture, not fixed production acceptance thresholds. Failed transactional counters are NULL because attempted actions are not committed writes. The engine capture identified `EngineEdition = 12` and build label `Microsoft SQL Azure (RTM) - 12.0.2000.8`.

These observations come from the author's supplied SQL result captures. They do not establish execution of every later code revision, concurrency safety, performance improvements or production readiness. Reconciliation runs after commit and cannot undo an earlier committed load.

## Technical references

- [SET XACT_ABORT](https://learn.microsoft.com/en-us/sql/t-sql/statements/set-xact-abort-transact-sql)
- [TRY…CATCH](https://learn.microsoft.com/en-us/sql/t-sql/language-elements/try-catch-transact-sql)
- [EXCEPT and INTERSECT](https://learn.microsoft.com/en-us/sql/t-sql/language-elements/set-operators-except-and-intersect-transact-sql)
- [SERVERPROPERTY](https://learn.microsoft.com/en-us/sql/t-sql/functions/serverproperty-transact-sql)
