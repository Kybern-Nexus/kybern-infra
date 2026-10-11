output "ecr_repositories" { value = module.ecr.repositories }
output "github_publisher_roles" { value = { for app, publisher in module.publisher : app => publisher.role_arn } }
output "upload_bucket" { value = module.uploads.name }
output "backup_bucket" { value = module.backups.name }
output "runtime_secret_names" { value = { for key, secret in aws_secretsmanager_secret.runtime : key => secret.name } }
output "shared_host" { value = { instance_id = data.aws_instance.shared_host.id, public_ip = data.aws_instance.shared_host.public_ip, iam_role = data.aws_iam_role.existing_host.name } }
output "domains" { value = var.domains }
