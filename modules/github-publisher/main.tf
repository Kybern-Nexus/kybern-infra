variable "role_name" { type = string }
variable "github_repository" { type = string }
variable "github_oidc_repository" {
  description = "Exact repository segment used in the GitHub OIDC subject, including immutable IDs when enabled."
  type        = string
  default     = null

  validation {
    condition     = var.github_oidc_repository == null ? true : can(regex("^[A-Za-z0-9_.-]+@[0-9]+/[A-Za-z0-9_.-]+@[0-9]+$", var.github_oidc_repository))
    error_message = "The immutable repository segment must be OWNER@OWNER-ID/REPO@REPO-ID."
  }
}
variable "github_environment" { type = string }
variable "oidc_provider_arn" { type = string }
variable "ecr_repository_arn" { type = string }
variable "tags" { type = map(string) }
resource "aws_iam_role" "this" {
  name                 = var.role_name
  max_session_duration = 3600
  assume_role_policy   = jsonencode({ Version = "2012-10-17", Statement = [{ Effect = "Allow", Principal = { Federated = var.oidc_provider_arn }, Action = "sts:AssumeRoleWithWebIdentity", Condition = { StringEquals = { "token.actions.githubusercontent.com:aud" = "sts.amazonaws.com", "token.actions.githubusercontent.com:sub" = "repo:${coalesce(var.github_oidc_repository, var.github_repository)}:environment:${var.github_environment}" } } }] })
  tags                 = var.tags
}
resource "aws_iam_role_policy" "publish" {
  role = aws_iam_role.this.id
  name = "publish-own-staging-image"
  policy = jsonencode({ Version = "2012-10-17", Statement = [
    { Effect = "Allow", Action = ["ecr:GetAuthorizationToken"], Resource = "*" },
    { Effect = "Allow", Action = ["ecr:BatchCheckLayerAvailability", "ecr:InitiateLayerUpload", "ecr:UploadLayerPart", "ecr:CompleteLayerUpload", "ecr:PutImage", "ecr:BatchGetImage", "ecr:GetDownloadUrlForLayer"], Resource = var.ecr_repository_arn }
  ] })
}
output "role_arn" { value = aws_iam_role.this.arn }
