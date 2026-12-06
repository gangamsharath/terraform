terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

# One provider per account (credentials from AWS CLI profiles)
provider "aws" {
  alias   = "account_a"
  region  = "us-east-1"
  profile = "account-a"
}

provider "aws" {
  alias   = "account_b"
  region  = "us-east-1"
  profile = "account-b"
}

locals {
  account_a_id = "000000000000"
  account_b_id = "111111111111"
  bucket_name  = "accountb-shared-bucket" # the single bucket roleC can use
}
