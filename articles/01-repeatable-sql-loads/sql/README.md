# Run the telecom load one step at a time

**Status: the author's supplied result captures document six core functional outcomes; see the [package README](../README.md#observed-functional-outcomes). Local package checks are structural checks, not a fresh SQL execution or proof that every later revision was rerun.**

Target: a learning **SQL database in Microsoft Fabric**, using its writable database connection. Do not select a Lakehouse SQL analytics endpoint. The experiment represents the target-application step of a nightly telecom load; it does not connect to a real operator, schedule a job or construct a complete warehouse.

## Data and isolation

The files create four tables and one procedure in the isolated `article_loads` schema. Existing `dbo`, `churnlab`, `practice` and personal temp tables are not changed.

A persistent demo schema lets you open separate query tabs or sessions between steps. This is a change from the earlier single-session temporary-table experiment.

The scripts require no pre-existing transaction and set IMPLICIT_TRANSACTIONS OFF where appropriate. Use one writer and keep the staged source fixed throughout the experiment.

## Run order

Open and execute only one file at a time. Save its actual result before proceeding.

| Order | File | Expected result | Rerun behavior |
| --- | --- | --- | --- |
| 1 | [00-setup.sql](00-setup.sql) | Source 4 rows; baseline and target 4 rows | Run once; existing schema stops setup without deleting it |
| 2 | [01-create-procedure.sql](01-create-procedure.sql) | Procedure definition saved; no load yet | Definition may be reapplied as a separate batch |
| 3 | [02-first-load.sql](02-first-load.sql) | Applies the batch and records actual counts; the untouched example happens to produce 2/1 | Can run again; no fixed action-count assertion |
| 4 | [03-replay.sql](03-replay.sql) | Observes replay counts; unchanged input/state should produce 0/0 | Counts are recorded, not compared to a fixed daily threshold |
| 5 | [04-reset-target.sql](04-reset-target.sql) | Original target 4 rows restored | Deliberately resets only CustomerCurrent; keeps receipts and source |
| 6 | [05-failure-without-transaction.sql](05-failure-without-transaction.sql) | Expected failure caught; 2 updates persist and customer 4 is absent | Leaves an intentionally partial target; reset before repeating |
| 7 | [04-reset-target.sql](04-reset-target.sql) again | Original target restored | Required before the next comparison |
| 8 | [06-failure-with-transaction.sql](06-failure-with-transaction.sql) | Expected failure caught; baseline restored; open transactions 0 | Can be repeated from intact baseline |
| 9 | [07-recover-load.sql](07-recover-load.sql) | Applies the batch after interruption and records actual committed counts | Can run again; action counts depend on current target state |
| 10 | [03-replay.sql](03-replay.sql) again | 0 updates, 0 inserts | Confirms the restored workflow can replay |
| 11 | [08-reconcile.sql](08-reconcile.sql) | Both difference queries empty; source-scope counts agree | Compares actual source/target content, without fixed customer IDs or daily action counts |
| Optional | [tests/01-retained-target-only-rows.sql](tests/01-retained-target-only-rows.sql) | Baseline rows outside the batch remain unchanged | Controlled experiment; baseline is a fixture, not production metadata |
| Review | [10-inspect-results.sql](10-inspect-results.sql) | Receipts, current rows, engine version | Read-only inspection |

The normal apply/replay/recovery calls never demand a fixed number of updates or inserts. They record the counts actually returned by the procedure. Counts in this guide describe the tiny example, not daily production acceptance thresholds. Content reconciliation uses the selected source data dynamically. Deliberate failure/reset and baseline-retention checks are separate controlled experiments.

## Important interpretation

- A reset is a deliberate exercise operation, not an incremental production loading strategy.
- Failure injection is for the lab only.
- Failed-call output counters are not treated as committed writes.
- RunReceipt is a small exercise receipt table written by the wrapper files. It is not production audit infrastructure.
- A Committed receipt means the load call completed; it is not a claim that independent content validation passed. Reconciled is recorded only after the separate content/count checks.
- Repeating an experiment can append a receipt even when business rows do not change. Idempotency here concerns CustomerCurrent, not the absence of every metadata side effect.
- Content/count checks run after commit. A failed assertion detects a problem; it cannot undo a committed load.
- Primary keys enforce unique input/target keys. Multi-writer concurrency and out-of-order source batches are not handled by this demonstration.
- The older [01-repeatable-load-lab.sql](01-repeatable-load-lab.sql) is retained only as a legacy customer/email-only experiment; do not mix its #Article tables with this sequence.

## If something fails unexpectedly

Keep the exact message, file name, target database and last successful step. Do not rerun setup or reset immediately: the current target may be the evidence needed to understand the failure. Expected injected errors are handled inside steps 05 and 06; an unhandled assertion error needs inspection.

## Recording a run

Record the script revision, date, actual engine, result sets and expected-versus-observed behavior. The scripts and documentation are ready for review; no execution receipt has been fabricated. See the [package README](../README.md#observed-functional-outcomes). Keep private run records locally.
