# Verification

From `modules/oidc-provider`, use Terraform 1.7+ and jq. Run
`terraform init -backend=false`, `terraform validate`, `terraform test`
and `bash tests/check-plan.sh`. The plan check verifies one registration,
a no-op on audience reordering, an in-place thumbprint update and a no-op
when the caller omits a previously managed thumbprint.
Initialize and validate `examples/basic` separately. Do not deploy the example.
