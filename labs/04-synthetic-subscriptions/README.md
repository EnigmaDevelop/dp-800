# Synthetic subscription analytics lab

**Status:** generated fixture and business assignments prepared. Generator-level reference, amount and date checks passed. T-SQL has not been executed in a live Fabric SQL database.

This is a small, entirely fictional subscription business. No real customers, transactions or company records are used. It is not calibrated to an industry churn benchmark. All names and example.com addresses are synthetic.

## Size and setup

- Customer: 30 rows
- Subscription: 33 rows
- SubscriptionEvent: 170 rows
- Invoice: 146 rows
- PaymentAttempt: 184 rows

Run [00-setup.sql](00-setup.sql) once in the learning SQL database. It creates a separate `churnlab` schema; existing `dbo` and `practice` objects are untouched. Confirm the reported counts. If the schema exists, the script stops; it never deletes previous work. Preserve exact errors before retrying.

Inspect the data dictionary and business definitions (local-only study material), then start the assignments (local-only study material). The setup contains transaction/error-handling scaffolding for reliable loading; mastering that scaffolding is not a prerequisite for this A–C workshop.

## Teaching method

Work on one assignment at a time. Attempt the SQL, inspect the actual rows and explain the business meaning. Hints and solution patterns are supplied only when requested. Review correctness after an attempt, then retry changed requirements independently. Keep Block D on hold until readiness is agreed.

## Provenance and reuse

This fixture was authored for this repository on 2026-12-15. Dataset content in this directory is dedicated under [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/). This dedication concerns the authored synthetic dataset, not unrelated repository content or third-party material. No external dataset was copied, sampled or transformed.

The earlier KKBOX source research is not the source of these records. This lab has no Kaggle account, third-party data download or paid model dependency.
