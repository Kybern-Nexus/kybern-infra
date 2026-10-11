# Kybern infrastructure rules

- Define all new V2 AWS resources in Terraform. No ad hoc AWS resource creation.
- Use modules and separate environment roots/tfvars; plain Terraform is the baseline.
- Never commit secrets, state, saved plans or provider credentials. Commit provider lock files.
- Reference shared V1 resources with data sources. Do not import or replace them without explicit review.
- Run terraform fmt and validate; inspect a saved plan before apply. Never auto-approve destructive plans.
- Application secrets are populated outside Terraform; Terraform owns secret metadata and access policies.
- Changes to shared IAM roles must use named additive policies and preserve existing attachments.
