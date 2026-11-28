# AWS Clean Rooms Data Collaboration

Two organisations answer a joint question without handing each other their data. Each side keeps its pseudonymised dataset in its own account; AWS Clean Rooms joins them in place and returns only aggregates that stand on a minimum number of distinct people. Everything is Terraform, and the Landing Zone is consumed, never recreated.

Business case: [docs/BUSINESS-CASE.md](docs/BUSINESS-CASE.md). Issues and fixes: [docs/ISSUES-RESOLVED.md](docs/ISSUES-RESOLVED.md).

## FinOps and encryption

Dev and Test use AWS-managed encryption keys. Prod uses customer-managed keys (CMK) where governance requires them, following the Landing Zone `key_strategy` output. Landing Zone keys are af-south-1 keys and cannot encrypt Ireland resources, so the Ireland buckets stay AWS-managed until the Landing Zone publishes eu-west-1 keys. Cost is pay-per-use (query compute, bytes stored, bytes scanned) with no crawler, cluster or NAT. Details in [docs/finops-and-kms.md](docs/finops-and-kms.md).

## Architecture

![Executive architecture](architecture/diagrams/executive-architecture.png)

![Collaboration model](architecture/diagrams/collaboration-model.png)

![Data flow](architecture/diagrams/data-flow.png)

![Security architecture](architecture/diagrams/security-architecture.png)

All diagrams are in [architecture/diagrams](architecture/diagrams): executive, landing-zone-integration, data-flow, logical, network, security, dr-resilience, terraform-deployment, collaboration-model, monitoring-and-audit.

## Regions

AWS Clean Rooms is not offered in af-south-1, so the data path (S3, Glue, Lake Formation, Athena, Clean Rooms, alerts) runs in eu-west-1 through the `aws.ireland` alias. Check date and sources: [docs/regional-availability.md](docs/regional-availability.md). Identifiers are keyed-hashed before upload, so no clear identifier leaves South Africa. No other Region is approved.

## How it works

1. Pseudonymise identifiers with `scripts/pseudonymise.py` (shared secret key, held by you).
2. Upload the CSV to the dataset bucket; the Glue table over it is declared in Terraform.
3. Athena validation queries check row counts, empty identifiers and distinct counts.
4. Lake Formation grants the Clean Rooms read role `SELECT` on the tables.
5. Each table becomes a Clean Rooms configured table with an **aggregation analysis rule**: the other member's table must be joined, only listed aggregates and dimensions are allowed, and a row is returned only when at least `minimum_aggregation_count` distinct identities back it.
6. Members run SQL from `queries/` with `scripts/run-query.sh`; results land in the results bucket; every query is logged.

## Landing Zone

Consumed through `terraform_remote_state`: contract version, Ireland Region, `key_strategy`, OIDC provider and the state bucket. See [docs/landing-zone-integration.md](docs/landing-zone-integration.md).

## Layout

| Path | Contents |
|---|---|
| `provider.tf`, `landing_zone.tf`, `main.tf`, `variables.tf`, `outputs.tf` | Root stack |
| `modules/data-lake` | Dataset and results buckets |
| `modules/glue` | Database and declared tables |
| `modules/lakeformation` | Data location, LF tag, grants |
| `modules/access` | Clean Rooms read and results roles |
| `modules/athena` | Validation workgroup and saved queries |
| `modules/cleanrooms` | Collaboration, membership, configured tables, associations, query log group |
| `modules/monitoring`, `modules/iam` | Ireland alerts; optional OIDC deploy roles |
| `datasets/` | Synthetic sample files and a partner definition |
| `queries/` | Aggregate collaboration queries |
| `environments/` | `common.tfvars` plus dev, test, prod examples |
| `docs/`, `runbooks/`, `tests/`, `scripts/` | Documentation, operations, unit tests, helpers |

## Deploy

```bash
cd environments/dev
cp backend.hcl.example backend.hcl
cp terraform.tfvars.example terraform.tfvars
cd ../..
scripts/tf.sh dev init
scripts/tf.sh dev plan
scripts/tf.sh dev apply
```

The deploying identity must be a Lake Formation administrator in eu-west-1. First run, partner onboarding and the acceptance checklist: [runbooks/operations.md](runbooks/operations.md).

## Documentation

| Document | Topic |
|---|---|
| [BUSINESS-CASE](docs/BUSINESS-CASE.md) | Problem, value, cost, risk |
| [ISSUES-RESOLVED](docs/ISSUES-RESOLVED.md) | Issues and how each is resolved |
| [DECISIONS](docs/DECISIONS.md) | ADRs |
| [threat-model](docs/threat-model.md) | Threats and controls |
| [dr-and-resilience](docs/dr-and-resilience.md) | RTO and RPO |
| [finops-and-kms](docs/finops-and-kms.md) | Cost and encryption |
| [testing-strategy](docs/testing-strategy.md) | Tests |
| [rbac](docs/rbac.md) | Access |
| [roadmap](docs/roadmap.md) | Next steps |
| [requirements-mapping](docs/requirements-mapping.md) | Brief to code |

## CI

`ci.yml` (fmt, validate, unit tests), `security.yml` (tfsec, checkov, trivy, gitleaks, bandit), `deploy.yml` (plan on pull request, apply on merge through OIDC roles).

---

## 👤 Author

**Emmanuel Mulenga** — Multi-Cloud Engineer
- 🌐 [![LinkedIn](https://img.shields.io/badge/LinkedIn-0A66C2?style=flat&logo=linkedin&logoColor=white)](https://www.linkedin.com/in/emmanuel-mulenga)
- 💻 [![GitHub Profile](https://img.shields.io/badge/GitHub-e--mulenga-181717?style=flat&logo=github)](https://github.com/e-mulenga)

---