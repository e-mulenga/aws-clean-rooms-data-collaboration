# FinOps and encryption

## Encryption statement

Dev and Test use AWS-managed encryption keys. Prod uses customer-managed keys (CMK) where governance requires them, following the Landing Zone `key_strategy` output (currently `aws-managed`, so no key is created and there is no key cost). The Landing Zone shared keys are af-south-1 keys and a KMS key cannot be used across Regions, so the Ireland buckets (SSE-S3) and the Athena workgroup results (SSE_S3) stay AWS-managed in every environment until the Landing Zone publishes eu-west-1 keys. Data is also protected before upload by keyed pseudonymisation of identifiers.

## Cost drivers

| Driver | Billed by | Guard |
|---|---|---|
| Clean Rooms protected queries | Compute units for the duration of a query | Queries are explicit actions (`scripts/run-query.sh`); the member that runs queries pays, so agree who that is |
| Clean Rooms collaboration and tables | No standing charge for tables or associations | none needed |
| S3 | Stored bytes and requests | Old versions expire in 30 days; results expire in 30 days |
| Glue Data Catalog | Objects stored and requests (small free tier) | Tables are declared, no crawler |
| Athena | Terabytes scanned | 1 GiB per query limit, validation queries only |
| CloudWatch Logs | Ingest and storage | Query log retention 365 days (audit requirement) |

Tags: `Project`, `Environment`, `Owner`, `CostCenter`. No KMS keys, NAT gateways or crawlers exist, so the idle cost is close to zero.

## Not created here

KMS keys, VPCs, endpoints, platform SNS topic, log archive buckets, the OIDC provider and the state bucket belong to the Landing Zone.
