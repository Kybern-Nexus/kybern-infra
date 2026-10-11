terraform {
  required_version = ">= 1.14, < 2.0"
  required_providers { aws = { source = "hashicorp/aws", version = "~> 6.0" } }
  backend "s3" {}
}
provider "aws" {
  region              = var.aws_region
  allowed_account_ids = [var.aws_account_id]
  default_tags { tags = { Project = "kybern-v2", Environment = "staging", ManagedBy = "terraform" } }
}
