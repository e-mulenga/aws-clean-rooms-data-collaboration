# Regional availability

Checked 2026-11-18. Primary Region af-south-1; the only other approved Region is eu-west-1 through the `ireland` alias, used only where a service is missing in Cape Town.

| Service | af-south-1 | eu-west-1 | Used here |
|---|---|---|---|
| AWS Clean Rooms | No | Yes | Ireland |
| S3, IAM, CloudWatch, EventBridge, SNS | Yes | Yes | Ireland (they must sit beside the data) |
| AWS Glue Data Catalog, Lake Formation, Athena | Not verified | Offered (core analytics services) | Ireland |

Why the whole data path is in Ireland: a Clean Rooms collaboration reads Glue tables of its own Region, so the dataset bucket, catalog, Lake Formation grants and Athena validation sit in eu-west-1 with it. Whether Glue, Lake Formation and Athena are offered in Cape Town was not verified and is not needed.

Landing Zone KMS keys are af-south-1 keys and cannot encrypt Ireland resources, so every Ireland bucket uses AWS-managed encryption (`docs/finops-and-kms.md`).

## Sources

- Clean Rooms supported Regions: https://docs.aws.amazon.com/general/latest/gr/cleanrooms.html
- AWS Regional Services list (re-check before any Region change): https://aws.amazon.com/about-aws/global-infrastructure/regional-product-services/

Re-check this page when you change Region or add analysis features.
