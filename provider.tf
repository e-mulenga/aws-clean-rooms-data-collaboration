terraform {
  required_version = ">= 1.10.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 6.27.0, < 7.0"
    }
    awscc = {
      source  = "hashicorp/awscc"
      version = ">= 1.60.0, < 2.0"
    }
  }

  backend "s3" {}
}

locals {
  default_tags = {
    Project     = "aws-clean-rooms-data-collaboration"
    Environment = var.environment
    ManagedBy   = "Terraform"
    Owner       = var.owner
    CostCenter  = var.cost_center
  }
}

# Cape Town (default): only the Landing Zone remote state is read from here. Nothing in this stack is created in af-south-1.
provider "aws" {
  region = var.primary_region

  default_tags {
    tags = local.default_tags
  }
}

# Ireland: AWS Clean Rooms is not offered in af-south-1 (docs/regional-availability.md). A collaboration can only use data
# catalogued in the Region of its membership, so the S3 data bucket, the Glue catalog, Lake Formation, Athena, the Clean Rooms
# collaboration and its monitoring all run in eu-west-1 through this alias. Data is pseudonymised BEFORE it is uploaded
# (docs/DECISIONS.md ADR-2).
provider "aws" {
  alias  = "ireland"
  region = var.ireland_region

  default_tags {
    tags = local.default_tags
  }
}

provider "awscc" {
  alias  = "ireland"
  region = var.ireland_region
}
