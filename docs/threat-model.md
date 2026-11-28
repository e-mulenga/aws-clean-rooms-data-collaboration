# Threat model

| # | Threat | Control |
|---|---|---|
| 1 | Raw identifiers reach the partner | Keyed hash before upload; partner sees only hashes and aggregates |
| 2 | Re-identification of a small group | Minimum distinct count on every output row; join to the other member required |
| 3 | Dictionary attack on hashes | HMAC with a secret key, not a plain hash; key kept out of the repository and rotated per collaboration |
| 4 | Key leaks | Key lives in the owner's secret store and the environment of the person who pseudonymises; rotate and re-upload |
| 5 | Query extracts rows | Aggregation rule allows only listed aggregates, group-by on dimension columns, and listed scalar functions |
| 6 | Partner queries columns it should not | `allowed_columns` limits the configured table |
| 7 | Clean Rooms role abused | Trust limited by `aws:SourceAccount` and `aws:SourceArn`; read limited to the named tables and bucket |
| 8 | Data bucket exposed | Public access blocked, TLS only, versioned, SSE-S3 |
| 9 | Results exfiltrated | Results bucket private, 30-day expiry, optional receiver allow-list |
| 10 | No audit trail | Query logging enabled, 365-day retention |
| 11 | Cross-border transfer (POPIA) | Pseudonymised before it leaves South Africa and only aggregates are returned. Whether this satisfies the transfer conditions for your data is a decision for your information officer or counsel |
| 12 | Secrets or data committed to Git | gitleaks in CI; tfvars and backend files git-ignored; sample data is synthetic |
| 13 | Supply chain | Providers pinned; tfsec, checkov, trivy, bandit on every pull request |
