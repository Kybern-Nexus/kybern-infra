# Production

Production receives an independent Terraform root, tfvars and state key when its
compute/database choices are approved. Do not reuse staging state or import V1
resources here automatically. Managed PostgreSQL is still a pending decision.
