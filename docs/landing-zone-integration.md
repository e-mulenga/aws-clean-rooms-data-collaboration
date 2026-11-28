# Landing Zone integration

| Landing Zone output | Used for |
|---|---|
| `contract_schema_version` | Precondition: must equal `expected_landing_zone_contract_version` |
| `eu_west_1.region` | Precondition: the Ireland Region used here is the one the Landing Zone approves |
| `key_strategy` | Reported as an output; Ireland resources cannot use af-south-1 keys |
| `github_oidc_provider_arn` | Trust for the optional plan and apply roles |
| `terraform_state` | State bucket for this stack's state key |

## Never created here

KMS keys, VPCs, endpoints, SNS topics in af-south-1, log buckets, the OIDC provider, the state bucket, Route 53 and ACM. The Ireland alert topic exists only because an alarm or event can notify only a topic in its own Region.

## Account-level items outside this stack

Lake Formation administrators and default permission settings are account level in eu-west-1. The identity that runs this stack must be a Lake Formation administrator there (`runbooks/operations.md`).
