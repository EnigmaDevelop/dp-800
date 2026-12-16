# Capstone — Support-ticket intelligence

**Status:** proposed teaching scenario; not implemented.

Build a small support-ticket system using synthetic records. Begin with relational integrity and ordinary SQL, then add access rules, tuning, controlled delivery and evaluated search. Add a model-backed answer layer only after retrieval works and endpoint access has been verified.

| Increment | Deliverable | Evidence required |
| --- | --- | --- |
| Relational core | Tickets, customers, messages and relationships | Deterministic expected query results and rejected invalid writes |
| Secure access | A documented access scenario | Allowed and denied operations under the intended principals |
| Performance | A query and index experiment | Comparable measured runs with environment details |
| Delivery | A versioned schema-change workflow | Successful validation and documented deployment behavior |
| Retrieval | Search over ticket content | Shared question set, relevance labels and retrieval metrics |
| Grounded answers | Answers with retrieved references | Evaluation of evidence support and unanswerable questions |

Keep platform-specific implementations explicit. A later SQL Server variant is a separate tested target, not proof that the Fabric version supports identical features. Model calls may require additional access and incur costs; record prerequisites before execution.

Synthetic examples must not contain real customer or company data. Generate a small fixed dataset first; scale it only when an experiment needs more data. No retrieval quality or performance results exist yet.
