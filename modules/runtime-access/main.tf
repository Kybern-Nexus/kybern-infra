variable "existing_role_name" { type = string }
variable "ecr_repository_arns" { type = list(string) }
variable "upload_bucket_arn" { type = string }
variable "backup_bucket_arn" { type = string }
variable "secret_arns" { type = list(string) }
resource "aws_iam_role_policy" "this" {
  name = "kybern-v2-staging-runtime"
  role = var.existing_role_name
  policy = jsonencode({ Version = "2012-10-17", Statement = [
    { Effect = "Allow", Action = ["ecr:GetAuthorizationToken"], Resource = "*" },
    { Effect = "Allow", Action = ["ecr:BatchCheckLayerAvailability", "ecr:BatchGetImage", "ecr:GetDownloadUrlForLayer"], Resource = var.ecr_repository_arns },
    { Effect = "Allow", Action = ["s3:GetObject", "s3:PutObject"], Resource = ["${var.upload_bucket_arn}/assignments/*", "${var.backup_bucket_arn}/postgres/*"] },
    { Effect = "Allow", Action = ["secretsmanager:GetSecretValue"], Resource = var.secret_arns }
  ] })
}
