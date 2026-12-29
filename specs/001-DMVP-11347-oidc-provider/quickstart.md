# Verification

From `modules/oidc-provider`, use Terraform 1.7+ to run
`terraform init -backend=false`, `terraform validate` and `terraform test -verbose`.
Check one registration and a repeat plan with no changes.
Initialize and validate `examples/basic` separately. Do not deploy the example.
