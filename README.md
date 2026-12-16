# Labs and Experiments for Technical Articles

I use this repository to share the labs and experiments behind my technical articles. Each package includes executable code and a README explaining the scenario, platform, run order, results and limitations.

My first experiment explores repeatable SQL loads in Fabric SQL Database. I tested first apply, replay, two interruption scenarios, recovery and reconciliation; the package README records the results.

## Experiments

| Package | Contents |
| --- | --- |
| [Repeatable SQL loads](articles/01-repeatable-sql-loads/README.md) | Telecom fixture, changed-row upsert, replay, transactional interruption, recovery and reconciliation |

## Repository scope

Public experiment packages live under [articles/](articles/README.md). Only their source code and README documentation are included, alongside this root README and the Git exclusion rules.

I keep article manuscripts and publication visuals outside this repository. The code comments and README documentation are in English.

## Platforms

Fabric SQL Database is the first experiment's target. A successful run on one platform does not establish support on another. Follow each package's prerequisites and runbook, including reset points and deliberately injected failures. Use a learning environment and synthetic data.

These are independent educational experiments, with their operational and verification limits documented in the package READMEs.
