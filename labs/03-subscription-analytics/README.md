# Subscription analytics — applied SQL workshop

**Status:** source research only; this workshop is not the active exercise route. KKBOX is excluded from selection because it does not meet the unrestricted open-license requirement. Use the [small synthetic subscription lab](../04-synthetic-subscriptions/README.md) for current practice. No source rows or analytical results are included here.

Practice SQL foundations, relationships and window functions against an actual subscription business. Complete this workshop before resuming the constraints/transaction block in Lab 02 (local-only study material).

## Dataset candidate

The previously investigated candidate was the **WSDM KKBOX Churn Prediction Challenge**, a historical music-subscription dataset. It contains member information and subscription transactions. It is publicly discoverable but governed by competition access/use rules; it is not an unrestricted open-data distribution and is not selected.

The source assessment (local-only study material) preserves the research findings; it is not an acquisition instruction for the current lab.

## Business contract before SQL

Start with the business brief (local-only study material). Document the distinction between a cancellation transaction, subscription expiry, and the competition churn label. Do not use these terms interchangeably.

The initial workshop needs member and transaction data only. Listening logs and machine-learning models are outside this workshop's scope. Preserve source fields and provenance; proposed analytical tables are not assertions about files that have not been inspected.

## Learning workflow

1. Obtain the original files through the official source and inspect their headers and coverage.
2. Agree on field meanings, record grain, analytical dates and population.
3. Prepare a repeatable import and a documented subset retaining complete available transaction histories for selected members.
4. Attempt one business assignment at a time from the workbook (local-only study material), without supplied SQL solutions.
5. Review submitted SQL and observed results, explain discrepancies and retry changed requirements independently.
6. Complete a separate practical review before resuming Block D.

Hints, SQL patterns and partial solutions are supplied only on request. Correctness review follows an attempt. New concepts should not be added merely to complete a calendar schedule.

## Data and publishing

Raw data, extracts and member-level query exports belong outside tracked public content. Publish authored code, source references and methodology subject to source conditions. Dataset rights do not inherit any code license attached to this repository. Check the applicability of source terms before publishing data-bearing article artifacts.

The main README and source report are educational documentation, not private study or conversation records.
