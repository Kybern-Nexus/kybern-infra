variable "role_name" { type = string }
variable "github_repository" { type = string }
variable "github_environment" { type = string }
variable "oidc_provider_arn" { type = string }
variable "ecr_repository_arn" { type = string }
variable "tags" { type = map(string) }
resource "aws_iam_role" "this" {
  name                 = var.role_name
  max_session_duration = 3600
  assume_role_policy   = jsonencode({ Version = "2012-10-17", Statement = [{ Effect = "Allow", Principal = { Federated = var.oidc_provider_arn }, Action = "sts:AssumeRoleWithWebIdentity", Condition = { StringEquals = { "token.actions.githubusercontent.com:aud" = "sts.amazonaws.com", "token.actions.githubusercontent.com:sub" = "repo:${var.github_repository}:environment:${var.github_environment}" } } }] })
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
