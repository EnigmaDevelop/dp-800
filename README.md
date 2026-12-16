# Labs and Experiments for Technical Articles

A collection of reproducible labs and experiments accompanying technical articles. Each package contains executable code and a README explaining the scenario, target platform, run order, observed results and limitations.

> Work in progress. The repeatable-load experiment has six observed functional outcomes documented in its README. No performance benchmark is claimed.

## Experiments

| Package | Contents |
| --- | --- |
| [Repeatable SQL loads](articles/01-repeatable-sql-loads/README.md) | Telecom fixture, changed-row upsert, replay, transactional interruption, recovery and reconciliation |

## Repository scope

Public experiment packages live under [articles/](articles/README.md). Only their source code and README documentation are included, alongside this root README and the Git exclusion rules.

Article manuscripts, publication visuals, editorial planning, personal study labs, notes, conversations and assistant configuration are maintained locally. Repository documentation and code comments use English.

## Platforms

Fabric SQL Database is the first experiment's target. A successful run on one platform does not establish support on another. Follow each package's prerequisites and runbook, including reset points and deliberately injected failures. Use a learning environment and synthetic data.

These are independent educational experiments, with their operational and verification limits documented in the package READMEs.
