variable "aws_account_id" {
  type = string
  validation {
    condition     = can(regex("^[0-9]{12}$", var.aws_account_id))
    error_message = "AWS account ID must contain twelve digits."
  }
}
variable "aws_region" { type = string }
variable "existing_instance_id" { type = string }
variable "existing_instance_role_name" { type = string }
variable "github_oidc_provider_arn" { type = string }
variable "github_organization" { type = string }
variable "github_environment" { type = string }
variable "upload_bucket_name" { type = string }
variable "backup_bucket_name" { type = string }
variable "domains" { type = map(string) }
