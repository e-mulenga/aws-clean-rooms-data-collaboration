# Requirements mapping

Source brief: "AWS Clean Rooms Data Collaboration".

| Brief item | Where |
|---|---|
| AWS Clean Rooms | `modules/cleanrooms` |
| Lake Formation | `modules/lakeformation` |
| Glue | `modules/glue` |
| Athena | `modules/athena` |
| S3 | `modules/data-lake` |
| KMS | AWS-managed encryption in Ireland; Landing Zone `key_strategy` followed (ADR-4, `docs/finops-and-kms.md`) |
| `datasets/` | `datasets/sample`, the `datasets` variable |
| `queries/` | `queries/*.sql`, `scripts/run-query.sh` |
| `architecture/`, `environments/`, README | 10 diagrams, `common.tfvars` plus env examples, `README.md` |
