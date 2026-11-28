#!/usr/bin/env bash
# Runs one SQL file as a Clean Rooms protected query and waits for the result. Usage: scripts/run-query.sh <env> <file.sql>
# Results go to the results location configured on the membership (results bucket, cleanrooms/ prefix).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
ENV="${1:?env}"; SQL="${2:?sql file}"
[ -f "$SQL" ] || { echo "no such file: $SQL" >&2; exit 2; }
MEMBERSHIP="$("$ROOT/scripts/tf.sh" "$ENV" output -raw membership_id)"
PARAMS="$(python3 -c 'import json,sys; print(json.dumps({"queryString": open(sys.argv[1]).read()}))' "$SQL")"

QID="$(aws cleanrooms start-protected-query --region eu-west-1 --type SQL \
  --membership-identifier "$MEMBERSHIP" --sql-parameters "$PARAMS" \
  --query 'protectedQuery.id' --output text)"
echo "Started protected query $QID"

while :; do
  STATUS="$(aws cleanrooms get-protected-query --region eu-west-1 --membership-identifier "$MEMBERSHIP" \
    --protected-query-identifier "$QID" --query 'protectedQuery.status' --output text)"
  case "$STATUS" in
    SUCCESS) echo "SUCCESS. Result in the results bucket under cleanrooms/."; exit 0 ;;
    FAILED|CANCELLED|TIMED_OUT) echo "Query ended with status $STATUS" >&2; exit 1 ;;
    *) echo "  $STATUS"; sleep 10 ;;
  esac
done
