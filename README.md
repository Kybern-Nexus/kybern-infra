# Kybern V2 infrastructure

Terraform owns all newly provisioned V2 AWS resources. Dockerfiles stay in each
application repository; Compose/Nginx operating files stay in kybern-api/deploy/staging.
Plain Terraform modules and environment tfvars are used; Terragrunt is not needed.

## Layout

- bootstrap: creates versioned, encrypted private Terraform-state storage.
- modules/ecr: immutable repositories, image scanning, untagged-image cleanup.
- modules/private-bucket: private, encrypted, versioned buckets with TLS enforcement.
- modules/github-publisher: one GitHub OIDC publishing role per app/repository.
- modules/runtime-access: a named additive V2 policy on the existing host role.
- environments/staging: ECR, uploads, backups, secret metadata and scoped IAM policies.
- environments/production: independent future environment; no deployment defined yet.

The shared EC2 instance, its security groups, existing IAM role and GitHub OIDC
provider are data sources. V1 and other sites are not imported, replaced or destroyed.
DNS is currently operator-managed in Cloudflare; Cloudflare IaC can be added after
provider access is supplied. No AWS services are provisioned by ad hoc scripts.

## Bootstrap once

Run from bootstrap:

```sh
terraform init
terraform plan -var-file=bootstrap.tfvars -out=bootstrap.tfplan
terraform apply bootstrap.tfplan
cp backend.tf.example backend.generated.tf
terraform init -migrate-state
```

Review plans before applying. Local bootstrap state and plans are ignored by Git.
Preserve them securely until remote-state migration is confirmed. Never destroy
the state bucket while any environment still uses it. State uses S3 lock files;
no DynamoDB lock table is required.

## Staging

Run from environments/staging after state bootstrap:

```sh
terraform init -backend-config=backend.hcl
terraform plan -var-file=staging.tfvars -out=staging.tfplan
terraform apply staging.tfplan
terraform output
```

The provider refuses credentials for other AWS accounts. No application secret
values are in tfvars or Terraform resources. Populate Secrets Manager separately
with dedicated staging email/payment credentials and a generated database password.
Never copy V1/production configuration. Upload permissions are restricted to the
assignments/ prefix. No production bucket access is granted by these policies.

Publish roles trust only each exact repository's GitHub environment `staging`.
Configure that environment to allow main; set its
AWS_STAGING_PUBLISH_ROLE_ARN variable to the corresponding Terraform output.
The initial environment uses manual workflow dispatch and successful main CI.
GitHub rejected required-reviewer protection for the current private-repository
billing plan. Add that protection when supported; it is not currently enforced.
Terraform manages the named `kybern-v2-staging-runtime` and
`kybern-v2-staging-historical-media-read` policies on the shared EC2 role and
preserves existing attachments. The historical media policy grants only
`s3:GetObject` on the staging uploads bucket's `legacy-imports/*` objects. It
does not grant bucket listing or historical object writes or deletions. This is
an instance-role grant, not a Gateway-only process identity; the Gateway still
enforces learner authorization. Any broader permissions already on that role
remain outside V2 ownership and require separate review.

Container access to the instance role requires suitable IMDS settings. Verify the
existing host first. Changes to shared-host metadata/networking need an explicitly
reviewed IaC adoption plan; do not modify them through AWS CLI as a shortcut.

## Operations and cleanup

Deploy API/worker/frontend images with immutable release tags. Keep database data
in the dedicated Compose volume and back it up to the staging backup bucket.
Ordinary deployments must not remove volumes. Terraform destroy does not remove
shared EC2/V1 resources. Nonempty S3/ECR resources deliberately refuse force deletion;
review backups/retention and remove staging contents explicitly before cleanup.
No restore rehearsal or live-provider acceptance is claimed by creating this repo.
