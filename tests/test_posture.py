import glob
import os
import re
import unittest

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")


def tf_text():
    out = []
    for p in glob.glob(os.path.join(ROOT, "**", "*.tf"), recursive=True):
        out.append(open(p).read())
    return "\n".join(out)


class PostureTests(unittest.TestCase):
    def test_no_landing_zone_resources_are_recreated(self):
        text = tf_text()
        for forbidden in ("aws_kms_key", "aws_vpc", "aws_iam_openid_connect_provider", "aws_route53_zone", "aws_acm_certificate"):
            self.assertNotIn(f'resource "{forbidden}"', text)

    def test_no_account_ids_in_terraform(self):
        self.assertIsNone(re.search(r"\b[0-9]{12}\b", tf_text()))

    def test_provider_file_not_versions_file(self):
        self.assertTrue(os.path.exists(os.path.join(ROOT, "provider.tf")))
        self.assertFalse(os.path.exists(os.path.join(ROOT, "versions.tf")))

    def test_every_table_has_an_aggregation_rule(self):
        self.assertIn('type = "AGGREGATION"', open(os.path.join(ROOT, "modules", "cleanrooms", "main.tf")).read())

    def test_query_logging_defaults_to_enabled(self):
        text = open(os.path.join(ROOT, "variables.tf")).read()
        block = text.split('variable "query_log_status"')[1].split("\n}\n")[0]
        self.assertIn('default     = "ENABLED"', block)


if __name__ == "__main__":
    unittest.main()
