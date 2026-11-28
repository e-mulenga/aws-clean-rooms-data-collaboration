#!/usr/bin/env bash
# Uploads one pseudonymised CSV to its dataset prefix. Usage: scripts/upload-datasets.sh <env> <table_name> <file.csv>
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
ENV="${1:?env}"; TABLE="${2:?table name (dataset key)}"; FILE="${3:?csv file}"
[ -f "$FILE" ] || { echo "no such file: $FILE" >&2; exit 2; }
BUCKET="$("$ROOT/scripts/tf.sh" "$ENV" output -raw data_bucket_name)"
aws s3 cp "$FILE" "s3://$BUCKET/datasets/$TABLE/$(basename "$FILE")" --region eu-west-1
echo "Uploaded to s3://$BUCKET/datasets/$TABLE/"
