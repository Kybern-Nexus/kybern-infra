data "aws_instance" "shared_host" { instance_id = var.existing_instance_id }
data "aws_iam_role" "existing_host" { name = var.existing_instance_role_name }
data "aws_iam_openid_connect_provider" "github" { arn = var.github_oidc_provider_arn }
locals {
  apps = { api = "kybern-api", academy = "kybern-academy-web", admin = "kybern-admin-web" }
  tags = { Project = "kybern-v2", Environment = "staging", ManagedBy = "terraform" }
}
module "ecr" {
  source           = "../../modules/ecr"
  repository_names = toset([for app in keys(local.apps) : "kybern-v2-staging-${app}"])
  tags             = local.tags
}
module "uploads" {
  source = "../../modules/private-bucket"
  name   = var.upload_bucket_name
  tags   = local.tags
}
module "backups" {
  source = "../../modules/private-bucket"
  name   = var.backup_bucket_name
  tags   = local.tags
}
resource "aws_secretsmanager_secret" "runtime" {
  for_each                = toset(["api-environment", "database-password"])
  name                    = "kybern/v2/staging/${each.value}"
  description             = "Operator-populated staging configuration; values are never held in Terraform"
  recovery_window_in_days = 7
  tags                    = local.tags
}
module "publisher" {
  for_each          = local.apps
  source            = "../../modules/github-publisher"
  role_name         = "kybern-v2-staging-publish-${each.key}"
  github_repository = "${var.github_organization}/${each.value}"
  # GitHub reports immutable subjects enabled for kybern-api.
  github_oidc_repository = each.key == "api" ? "${var.github_organization}@191114198/${each.value}@1306617788" : null
  github_environment     = var.github_environment
  oidc_provider_arn      = data.aws_iam_openid_connect_provider.github.arn
  ecr_repository_arn     = module.ecr.repositories["kybern-v2-staging-${each.key}"].arn
  tags                   = local.tags
}
module "host_permissions" {
  source              = "../../modules/runtime-access"
  existing_role_name  = data.aws_iam_role.existing_host.name
  ecr_repository_arns = [for repo in values(module.ecr.repositories) : repo.arn]
  upload_bucket_arn   = module.uploads.arn
  backup_bucket_arn   = module.backups.arn
  secret_arns         = [for secret in values(aws_secretsmanager_secret.runtime) : secret.arn]
}
