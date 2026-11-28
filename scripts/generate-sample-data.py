#!/usr/bin/env python3
"""Write the synthetic sample datasets in datasets/sample (deterministic, no real people).

Creates raw customers like customer0007@example.com, then pseudonymises them with the DEMO key below, exactly as a real
run would. The demo key is public and only protects fictional data: never use it for real data.
"""
import csv
import os
import random
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from pseudonymise import pseudonymise_value  # noqa: E402

DEMO_KEY = b"demo-key-for-synthetic-data-only"
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "datasets", "sample")
PROVINCES = ["Gauteng", "Western Cape", "KwaZulu-Natal", "Eastern Cape", "Free State"]
CATEGORIES = ["groceries", "electronics", "apparel", "home", "beauty"]
CHANNELS = ["social", "video", "display", "audio"]
CAMPAIGNS = ["spring-launch", "summer-sale"]


def h(i: int) -> str:
    return pseudonymise_value(f"customer{i:04d}@example.com", DEMO_KEY)


def main() -> None:
    rnd = random.Random(20261118)  # nosec B311 - synthetic sample data, not a security use
    os.makedirs(OUT, exist_ok=True)

    with open(os.path.join(OUT, "retail_purchases.csv"), "w", newline="") as f:
        w = csv.writer(f)
        w.writerow(["customer_hash", "order_date", "product_category", "province", "order_value"])
        for _ in range(1500):
            c = rnd.randint(1, 600)
            w.writerow([h(c), f"2026-{rnd.randint(1, 6):02d}-{rnd.randint(1, 28):02d}", rnd.choice(CATEGORIES),
                        PROVINCES[c % len(PROVINCES)], round(rnd.uniform(30, 1800), 2)])

    # The media partner reached customers 200..900, so 200..600 overlap with the retailer.
    with open(os.path.join(OUT, "media_exposures.csv"), "w", newline="") as f:
        w = csv.writer(f)
        w.writerow(["customer_hash", "campaign_id", "channel", "exposure_date", "impressions"])
        for _ in range(2500):
            c = rnd.randint(200, 900)
            w.writerow([h(c), rnd.choice(CAMPAIGNS), rnd.choice(CHANNELS),
                        f"2026-{rnd.randint(1, 5):02d}-{rnd.randint(1, 28):02d}", rnd.randint(1, 12)])


if __name__ == "__main__":
    main()
