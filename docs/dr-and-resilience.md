# Resilience, RTO and RPO

The stack holds no state that code cannot rebuild. The dataset files are copies of your source data.

| Failure | Effect | Recovery | RTO | RPO |
|---|---|---|---|---|
| Dataset file overwritten or deleted | Wrong or missing results | Restore the S3 version (30 days) or re-upload from source | 1 hour | 0 within 30 days |
| Glue table dropped | Queries fail | `terraform apply` recreates it | 30 minutes | 0 |
| Association or configured table deleted | Member cannot query | `terraform apply` recreates them | 30 minutes | 0 |
| Results lost after 30 days | Old results gone | Re-run the saved query | Minutes per query | Results older than 30 days |
| Collaboration deleted by the creator | All members lose the room | Creator re-creates it, invites members again, members re-apply | Hours (needs partner action) | 0 (data is untouched) |
| eu-west-1 impaired | No queries | Wait; moving to another Region needs a data-residency decision first | Hours | 0 |
| Query log group deleted | Audit gap | Re-apply; keep the account-level trail (CloudTrail) | Minutes | Gap size |
