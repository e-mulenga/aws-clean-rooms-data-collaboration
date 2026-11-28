import csv
import glob
import os
import re
import unittest

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
TABLES = {"retail_purchases", "media_exposures"}


def sql_files():
    return sorted(glob.glob(os.path.join(ROOT, "queries", "*.sql")))


class QueryTests(unittest.TestCase):
    def test_queries_exist(self):
        self.assertGreaterEqual(len(sql_files()), 3)

    def test_every_query_joins_aggregates_and_groups(self):
        for path in sql_files():
            text = open(path).read().upper()
            with self.subTest(path=os.path.basename(path)):
                self.assertIn("JOIN", text)
                self.assertIn("GROUP BY", text)
                self.assertTrue("COUNT(DISTINCT" in text or "SUM(" in text)

    def test_no_select_star_and_no_raw_identifier_output(self):
        for path in sql_files():
            body = "\n".join(l for l in open(path).read().splitlines() if not l.strip().startswith("--"))
            select = re.split(r"\bFROM\b", body, flags=re.I)[0]
            with self.subTest(path=os.path.basename(path)):
                self.assertNotIn("*", select)
                self.assertNotRegex(select, r"(?i)(?<!distinct\s)(?<!\()\b\w+\.customer_hash\b\s*(,|$)")

    def test_only_known_tables(self):
        for path in sql_files():
            text = "\n".join(l for l in open(path).read().splitlines() if not l.strip().startswith("--"))
            used = set(re.findall(r"\b(?:FROM|JOIN)\s+([a-z_]+)", text, flags=re.I))
            with self.subTest(path=os.path.basename(path)):
                self.assertTrue(used <= TABLES, used)


class SampleDataTests(unittest.TestCase):
    def rows(self, name):
        with open(os.path.join(ROOT, "datasets", "sample", name), newline="") as f:
            return list(csv.DictReader(f))

    def test_headers_match_the_dataset_definition(self):
        tfvars = open(os.path.join(ROOT, "environments", "common.tfvars")).read()
        names = re.findall(r'name = "([a-z_]+)", type', tfvars)
        self.assertEqual(names, list(self.rows("retail_purchases.csv")[0].keys()))

    def test_identifiers_are_hashes_not_emails(self):
        for name in ("retail_purchases.csv", "media_exposures.csv"):
            for row in self.rows(name):
                self.assertRegex(row["customer_hash"], r"^[0-9a-f]{64}$")
                self.assertNotIn("@", " ".join(row.values()))

    def test_overlap_exceeds_the_minimum_count(self):
        a = {r["customer_hash"] for r in self.rows("retail_purchases.csv")}
        b = {r["customer_hash"] for r in self.rows("media_exposures.csv")}
        self.assertGreater(len(a & b), 100)

    def test_every_dimension_value_is_backed_by_enough_customers(self):
        by_category = {}
        for r in self.rows("retail_purchases.csv"):
            by_category.setdefault(r["product_category"], set()).add(r["customer_hash"])
        self.assertTrue(all(len(v) >= 10 for v in by_category.values()))


if __name__ == "__main__":
    unittest.main()
