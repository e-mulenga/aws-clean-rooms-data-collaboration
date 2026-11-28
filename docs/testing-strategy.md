# Testing strategy

| Layer | What | How |
|---|---|---|
| Unit | Pseudonymisation (determinism, normalisation, key required), sample data shape, query rules, repository posture | `python3 -I -m unittest discover -s tests` |
| Static | Format and validate | `terraform fmt -check -recursive`, `terraform init -backend=false && terraform validate` in CI |
| Security | IaC, filesystem, secrets, Python | tfsec, checkov, trivy, gitleaks, bandit in `security.yml` |
| Plan | Review of what will change | `deploy.yml` plan on pull requests |
| Data validation | Row counts, empty identifiers, distinct identifiers before each upload | Athena named queries (`<table>-row-count`, `-null-identifiers`, `-distinct-identifiers`) |
| Acceptance (dev) | Upload sample data, run each query in `queries/`, confirm small groups are suppressed | Checklist in `runbooks/operations.md` |
