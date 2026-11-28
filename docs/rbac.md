# Access control

| Principal | Access | How |
|---|---|---|
| Collaboration creator | Creates the room, invites members, sets abilities | `creator_abilities`, `invited_members` |
| Invited member | Contributes tables, queries if given `CAN_QUERY`, receives results if given `CAN_RECEIVE_RESULTS` | Member abilities in the collaboration |
| Result receivers | Optionally limited to named accounts per table | `allowed_result_receivers` |
| Clean Rooms table-read role | Glue read on the contributed tables, S3 read on the dataset bucket, Lake Formation `SELECT` | `modules/access`, `modules/lakeformation` |
| Clean Rooms results role | `PutObject` on `cleanrooms/` in the results bucket | `modules/access` |
| Data owner | Uploads pseudonymised files, runs Athena validation | Own IAM identity |
| Pipeline | Plan (read-only) and apply | OIDC roles |

Both roles trust only the Clean Rooms service and only for memberships of this account.
