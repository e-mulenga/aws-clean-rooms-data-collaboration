import csv
import os
import subprocess
import sys
import tempfile
import unittest

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
sys.path.insert(0, os.path.join(ROOT, "scripts"))
import pseudonymise  # noqa: E402

KEY = b"0123456789abcdef-test-key"


class PseudonymiseTests(unittest.TestCase):
    def test_same_person_same_hash(self):
        self.assertEqual(pseudonymise.pseudonymise_value("A@x.com ", KEY), pseudonymise.pseudonymise_value("a@x.com", KEY))

    def test_different_key_different_hash(self):
        self.assertNotEqual(pseudonymise.pseudonymise_value("a@x.com", KEY), pseudonymise.pseudonymise_value("a@x.com", b"another-key-123456"))

    def test_hash_hides_the_value(self):
        out = pseudonymise.pseudonymise_value("a@x.com", KEY)
        self.assertNotIn("a@x.com", out)
        self.assertEqual(len(out), 64)

    def test_empty_stays_empty(self):
        self.assertEqual(pseudonymise.pseudonymise_value("  ", KEY), "")

    def test_only_named_columns_change(self):
        rows = [{"email": "a@x.com", "amount": "10"}]
        out = list(pseudonymise.pseudonymise_rows(rows, ["email"], KEY))[0]
        self.assertEqual(out["amount"], "10")
        self.assertNotEqual(out["email"], "a@x.com")

    def test_unknown_column_is_an_error(self):
        with self.assertRaises(KeyError):
            list(pseudonymise.pseudonymise_rows([{"a": "1"}], ["missing"], KEY))

    def _run(self, env_key, columns):
        with tempfile.TemporaryDirectory() as tmp:
            src, dst = os.path.join(tmp, "in.csv"), os.path.join(tmp, "out.csv")
            with open(src, "w", newline="") as f:
                csv.writer(f).writerows([["email", "n"], ["a@x.com", "1"]])
            env = {k: v for k, v in os.environ.items() if k != "CLEANROOMS_JOIN_KEY"}
            if env_key:
                env["CLEANROOMS_JOIN_KEY"] = env_key
            proc = subprocess.run([sys.executable, "-I", os.path.join(ROOT, "scripts", "pseudonymise.py"), src, dst, "--columns", *columns],
                                  env=env, capture_output=True, text=True)
            rows = None
            if os.path.exists(dst):
                with open(dst) as f:
                    rows = list(csv.DictReader(f))
            return proc, rows

    def test_cli_requires_a_key(self):
        proc, _ = self._run("", ["email"])
        self.assertEqual(proc.returncode, 2)

    def test_cli_rejects_missing_column(self):
        proc, _ = self._run("0123456789abcdef", ["nope"])
        self.assertEqual(proc.returncode, 2)

    def test_cli_writes_hashed_file(self):
        proc, rows = self._run("0123456789abcdef", ["email"])
        self.assertEqual(proc.returncode, 0, proc.stderr)
        self.assertEqual(len(rows[0]["email"]), 64)


if __name__ == "__main__":
    unittest.main()
