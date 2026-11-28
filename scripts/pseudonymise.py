#!/usr/bin/env python3
"""Replace identifier columns of a CSV with keyed hashes (HMAC-SHA256) before the file is uploaded.

Both collaborators run this with the SAME secret key, agreed outside this repository, so the same person produces the
same hash on both sides and the tables can be joined without either side seeing the other's identifiers.
The key is read from the environment (CLEANROOMS_JOIN_KEY), never from a file in the repository.

  CLEANROOMS_JOIN_KEY=... python3 scripts/pseudonymise.py in.csv out.csv --columns email

Values are trimmed and lower-cased first, so "A@x.com " and "a@x.com" match. Empty values stay empty (the validation
queries flag them). Pseudonymised data is still personal information under POPIA while the key exists: keep the key
in your own secret store and rotate it per collaboration.
"""
import argparse
import csv
import hashlib
import hmac
import os
import sys


def pseudonymise_value(value: str, key: bytes) -> str:
    cleaned = value.strip().lower()
    if not cleaned:
        return ""
    return hmac.new(key, cleaned.encode("utf-8"), hashlib.sha256).hexdigest()


def pseudonymise_rows(rows, columns, key: bytes):
    """Yield rows (dicts) with the named columns replaced. Raises KeyError for an unknown column."""
    for row in rows:
        out = dict(row)
        for column in columns:
            out[column] = pseudonymise_value(row[column], key)
        yield out


def main(argv=None) -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("source")
    parser.add_argument("target")
    parser.add_argument("--columns", nargs="+", required=True, help="identifier columns to pseudonymise")
    args = parser.parse_args(argv)

    secret = os.environ.get("CLEANROOMS_JOIN_KEY", "")
    if len(secret) < 16:
        print("Set CLEANROOMS_JOIN_KEY to the shared secret (at least 16 characters).", file=sys.stderr)
        return 2

    with open(args.source, newline="", encoding="utf-8") as src:
        reader = csv.DictReader(src)
        missing = [c for c in args.columns if c not in (reader.fieldnames or [])]
        if missing:
            print(f"Columns not found in the file: {', '.join(missing)}", file=sys.stderr)
            return 2
        with open(args.target, "w", newline="", encoding="utf-8") as dst:
            writer = csv.DictWriter(dst, fieldnames=reader.fieldnames)
            writer.writeheader()
            for row in pseudonymise_rows(reader, args.columns, secret.encode("utf-8")):
                writer.writerow(row)
    return 0


if __name__ == "__main__":
    sys.exit(main())
