# Collaboration queries

Aggregate queries for the sample collaboration, run with `scripts/run-query.sh <env> queries/<file>.sql`.
Rules enforced by the analysis rules and checked in `tests/test_queries.py`:

- every query joins the two members' tables on the pseudonymised identifier
- every query aggregates (`COUNT(DISTINCT ...)`, `SUM`) and groups only by dimension columns
- no `SELECT *` and no raw identifier in the output
- a row is returned only when at least `minimum_aggregation_count` distinct customers stand behind it
