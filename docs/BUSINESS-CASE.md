# Business case: collaborate on data without sharing it

## Problem

| Pain | What it looks like |
|---|---|
| Valuable questions need two organisations' data | "Did our campaign lift this retailer's sales?" cannot be answered by either side alone |
| Sharing raw data is slow or impossible | Legal review, data-sharing agreements and copies of customer lists that live on indefinitely |
| Personal information risk (POPIA) | Every copied file is another place a breach can happen and another party to account for |
| No control after hand-over | Once a file leaves, nobody can limit what is asked of it |
| No evidence of what was asked | Manual exchanges leave no audit trail |

## What this repository delivers

| Pain | Capability | Where |
|---|---|---|
| Questions that need both data sets | An AWS Clean Rooms collaboration where each side keeps its data in its own account and queries join them in place | `modules/cleanrooms` |
| Slow, copy-based sharing | Each side contributes a table through a Glue catalog entry; nothing is copied to the other party | `modules/glue`, `modules/cleanrooms` |
| Personal information risk | Identifiers are keyed-hashed before upload; only aggregates over a minimum number of people are returned | `scripts/pseudonymise.py`, aggregation rules |
| No control after hand-over | Analysis rules fix which columns may be joined, grouped and aggregated and which functions may be used | `variables.tf` `datasets` |
| No audit evidence | Query logging on, 365-day retention, results in a private bucket | `modules/cleanrooms`, `modules/data-lake` |

## How the value is measured

| Measure | Source |
|---|---|
| Time from agreement to first answer | Dates of the collaboration creation and the first successful protected query |
| Questions answered without a data copy | Count of protected queries in the query log group |
| Privacy protection in force | Share of tables with an analysis rule (all of them) and the configured minimum count |
| Cost per answer | Clean Rooms query compute plus S3, Glue and Athena, tagged `Project`, divided by successful queries |

Worked example with assumptions to replace: if each manual data-sharing exercise takes about three weeks of legal and engineering time and the collaboration answers a new question in a day, every new question saves roughly two working weeks.

## Costs

Pay-per-use. Clean Rooms bills for query compute while a protected query runs (one query uses at least one compute unit for its duration) and the party responsible for query compute pays; S3 and Glue Data Catalog charges are small at this scale; Athena bills per terabyte scanned and the workgroup scan limit caps a runaway query. No crawler, cluster or always-on resource is created. See `docs/finops-and-kms.md`.

## Risks and how they are handled

| Risk | Handling |
|---|---|
| Clean Rooms is not offered in af-south-1 | Everything runs in eu-west-1 through the `ireland` alias, with the check date and sources in `docs/regional-availability.md` |
| Pseudonymised data is still personal information under POPIA | Keyed hash with a key you keep, aggregates only, minimum counts, no copy to the partner; cross-border transfer needs your own legal confirmation (`docs/threat-model.md`) |
| Small groups can be re-identified | Minimum distinct count on every output row, join to the other member required |
| Wrong schema or dirty identifiers waste a run | Athena validation queries check row counts, empty identifiers and distinct counts first |
| Partner mis-uses the room | Abilities per member, optional list of allowed result receivers, query log |

## Decision

Build the collaboration as code so every rule that protects customers is reviewed in a pull request and repeatable for the next partner.
