terraform {
  # 1.11 or newer, for S3 state locking without DynamoDB
  required_version = ">= 1.11"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0" # any 6.x version, but not 7.0
    }
  }
}
