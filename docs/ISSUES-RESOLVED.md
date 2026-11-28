# Issues resolved

| # | Issue | Resolution | Evidence |
|---|---|---|---|
| 1 | Two organisations cannot answer a joint question without copying data | Clean Rooms collaboration; each side keeps its data | `modules/cleanrooms` |
| 2 | Clean Rooms is missing in Cape Town | Ireland alias, one Region for the whole data path, sources and date recorded | `provider.tf`, ADR-1 |
| 3 | Customer identifiers must not cross in clear | Keyed HMAC-SHA256 before upload, shared key held outside the repository | `scripts/pseudonymise.py`, `tests/test_pseudonymise.py` |
| 4 | Row-level extraction through clever queries | Aggregation rule: join required, minimum distinct identities, allowed functions only | `modules/cleanrooms`, ADR-3 |
| 5 | The aws provider has no analysis rule or association resources | awscc provider for configured tables and associations; aws provider for the rest | `modules/cleanrooms` |
| 6 | Clean Rooms reads data with broad permissions | Dedicated read role: Glue read on the named tables, S3 read on the dataset bucket only; trust limited to Clean Rooms for this account's memberships | `modules/access` |
| 7 | Lake Formation blocks Clean Rooms or grants too much | Data location registered, `SELECT` and `DESCRIBE` for the one role, tables labelled with an LF tag | `modules/lakeformation` |
| 8 | Schema drift between files and catalog | Tables declared in Terraform from the `datasets` variable, validated by variable rules | `variables.tf`, `modules/glue` |
| 9 | Crawler cost and surprises | No crawler: explicit tables | ADR-5 |
| 10 | Bad files discovered after the query | Athena validation queries (counts, null identifiers, distinct identifiers) saved per table | `main.tf` `validation_queries` |
| 11 | Runaway Athena scan | Workgroup scan limit enforced for every client | `modules/athena` |
| 12 | No evidence of who queried what | Query logging on with 365-day retention | `modules/cleanrooms` |
| 13 | Results kept forever | Results bucket lifecycle (30 days) | `modules/data-lake` |
| 14 | Alerts cannot cross Regions | Own Ireland topic; failed Athena queries notify it | `main.tf` |
| 15 | Landing Zone resources recreated per workload | Remote state contract check; no keys, VPCs, OIDC provider or state bucket created | `landing_zone.tf`, `tests/test_posture.py` |
| 16 | Partner onboarding is manual | `create_collaboration = false` plus `collaboration_id` joins an existing room with the same code | ADR-6 |
| 17 | Queries that leak identifiers get committed | Tests reject `SELECT *`, raw identifier output and unknown tables | `tests/test_queries.py` |
