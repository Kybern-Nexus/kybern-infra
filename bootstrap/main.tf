terraform {
  required_version = ">= 1.14, < 2.0"
  required_providers { aws = { source = "hashicorp/aws", version = "~> 6.0" } }
}
variable "aws_account_id" { type = string }
variable "aws_region" { type = string }
variable "state_bucket_name" { type = string }
provider "aws" {
  region              = var.aws_region
  allowed_account_ids = [var.aws_account_id]
}
module "state_bucket" {
  source = "../modules/private-bucket"
  name   = var.state_bucket_name
  tags   = { Project = "kybern-v2", Purpose = "terraform-state", ManagedBy = "terraform" }
}
output "state_bucket" { value = module.state_bucket.name }
