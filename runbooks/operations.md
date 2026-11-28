# Operations runbook

## Before the first apply

The identity running Terraform must be a Lake Formation administrator in eu-west-1 (Lake Formation console, Administrative roles and tasks). That setting is account level and is not managed here.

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

## Load and validate your data

1. Pseudonymise: `CLEANROOMS_JOIN_KEY=<shared key> python3 scripts/pseudonymise.py raw.csv clean.csv --columns email`
2. Upload: `scripts/upload-datasets.sh dev retail_purchases clean.csv`
3. In the Athena console (eu-west-1) open the workgroup printed by the `athena_workgroup` output, run the saved queries `<table>-null-identifiers` (must be 0), `<table>-row-count` and `<table>-distinct-identifiers` (must exceed `minimum_aggregation_count`).

The sample files in `datasets/sample` can be uploaded as they are for a first run.

## Invite a partner

Add the partner to `invited_members`, apply, and send them `collaboration_id`. They deploy this repository with `create_collaboration = false`, that ID and their own dataset definition (`datasets/sample/media-partner.tfvars.example`). Agree the pseudonymisation key and `minimum_aggregation_count` with them first.

## Run a query

`scripts/run-query.sh dev queries/overlap-by-campaign.sql` then read the result under `cleanrooms/` in the results bucket.

## Acceptance checklist (dev)

- [ ] Both tables show under `table_names_in_sql`
- [ ] Each validation query returns the expected value
- [ ] `overlap-by-campaign.sql` returns rows
- [ ] A query that selects a raw identifier or has no join is rejected
- [ ] Rows with fewer distinct customers than the minimum are absent
- [ ] Log events appear in the group printed by `query_log_group` (if the group name differs, correct it in `modules/cleanrooms` and apply)
- [ ] A deliberately failing Athena query sends a message to the alert topic

## Alerts

| Alert | First action |
|---|---|
| Athena query failed | Open the failed query in the console; usually a schema mismatch between file and table |

## Rotate the pseudonymisation key

Agree a new key with every member, re-pseudonymise from source, upload, and re-run the validation queries. Old hashes no longer match.

## Destroy

`force_destroy = false` protects the buckets. Empty them deliberately before destroying a non-production environment. Leaving a collaboration is done by the member in the Clean Rooms console.
