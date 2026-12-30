# IAM OIDC provider

Use one module instance per issuer URL in each AWS account. The caller supplies
the AWS provider configuration and owns OIDC discovery, signing keys and any
role trust policy. This module creates only the IAM registration.

## Usage

From a checkout of this repository, the [basic example](examples/basic/1-example.tf) uses the local module.

```hcl
module "issuer" {
  source = "../.."

  issuer_url     = "https://issuer.example.org/clusters/demo"
  client_id_list = ["sts.amazonaws.com"]
  tags           = { Environment = "demo" }
}
```

For registry consumption, use `dasmeta/iam/aws//modules/oidc-provider` and pin
a published version whose tag contains this directory. For pre-release review,
use the Git source `git::https://github.com/dasmeta/terraform-aws-iam.git//modules/oidc-provider?ref=<commit-sha>`
with an immutable revision and omit the registry `version` argument.

Set `issuer_url` to the exact token `iss` value. Preserve path case and any
trailing slash. Use `module.issuer.provider_arn` as the federated principal
in a separately managed trust policy. For this example,
`"${module.issuer.condition_key_prefix}:aud"` yields
`issuer.example.org/clusters/demo:aud`. Append `:sub` for the subject key.
Specify all allowed audiences explicitly. The module adds none.

## Certificate handling

The module requires Terraform 1.3+ and AWS provider 5.81.0 or later in the
5.x or 6.x series. [Version 5.81.0](https://github.com/hashicorp/terraform-provider-aws/issues/35112)
made `thumbprint_list` optional. By default Terraform does no TLS lookup.
On creation IAM retrieves the top intermediate CA thumbprint. IAM normally
verifies the JWKS server certificate against its trusted root CAs and uses
thumbprints for fallback verification.

If you manage thumbprints explicitly, pass one to five 40-digit hexadecimal
SHA-1 certificate fingerprints. Cover both discovery and JWKS endpoints if
their hosts or certificates differ. During rotation include the current and
new values until the transition is complete. Removing the input later does
not clear saved values or ask IAM to retrieve a fresh thumbprint.

## Delivery decisions for v1.4.0

The proposed aspect checks cover registration risks. Existing mock tests
exercise planned lifecycle actions. Delivery supplies live consumer evidence,
pricing context and state reconciliation where applicable.

[Proposed V1 YAML](delivery.yaml) illustrates the same decisions across
different caller layouts. The draft describes the released interface and
requires review before use.

Start here when the requested outcome is one IAM registration for an approved
issuer in one account. For example, the [basic caller](examples/basic/1-example.tf)
supplies a path-based URL and one audience. The same inputs can lead to
creation, import, reuse or a stop depending on ownership.

### Resolve the target

Confirm the approved AWS account and provider configuration, workspace,
module address, exact issuer, complete audience set, tags and certificate
policy. Compare current IAM inventory and Terraform state with the requested
inputs. Verify the issuer's discovery endpoint and public signing keys with
the issuer owner. Identify roles and consumers that depend on the registration.
Record current settings and a recovery owner before making changes.

| Observed state | Action | Acceptable plan for this scope |
| --- | --- | --- |
| Absence confirmed in IAM and state | Create once in the designated workspace | One provider creation, no unrelated changes |
| Same owner and matching inputs | Reuse the registration | No resource changes |
| Existing provider managed elsewhere | Reference it through its owner's approved handoff | No second registration or import |
| Existing provider confirmed unmanaged | Obtain adoption approval, match the configuration and follow [import guidance](#import-and-changes) | Import only, then a clean plan before any separate update |
| Same issuer, approved settings differ | Review every affected consumer and the exact audience, tag or thumbprint delta | Only the approved in-place update |
| Issuer URL changes | Stop routine delivery and coordinate migration with the issuer and role owners | Replacement requires a separately reviewed transition and recovery plan |

Missing evidence, ambiguous ownership, a state mismatch or an unexpected
delete blocks the change. Ask the workspace owner to reconcile state. Route
unsupported module behavior to the maintainer. Changes to discovery hosting,
role trust or workload permissions need their own reviewed instructions.

### Verify and recover

After authorized execution, compare the observed ARN, exact issuer, complete
audience set, tags and applicable certificate settings with the approved
target. Verify both [outputs](#outputs), including path case and trailing
slash, then require a clean repeat plan. Retain the revision, plan, run and
sanitized results. For a workload access request, the caller must also prove
the intended access and denial cases through its federation procedure.

- **Creation** — On failure, reconcile IAM and state before retrying.
  Require verified absence of dependents and explicit removal approval
  before deleting a new registration.
- **Import** — On an unexpected diff, stop before apply. Have the workspace
  owner review the binding and correct state under the approved procedure.
  Preserve the live provider.
- **Update** — Review the prior approved values against current consumer
  requirements. Restore only through a reviewed plan and repeat verification.
  For explicit fingerprints follow [certificate handling](#certificate-handling).
  Omitting the input cannot restore earlier values.
- **Replacement or partial execution** — Pause dependent work. Escalate to
  the migration owner with observed state and use the approved recovery plan.

## Import and changes

Before creating a registration, check whether another workspace already owns
the issuer in this account. Keep a single owner. To adopt an unmanaged provider,
match its URL, client IDs, tags and intended certificate settings first. From
the root with the module call above, substitute the actual ARN and run

```sh
terraform import 'module.issuer.aws_iam_openid_connect_provider.this' \
  'arn:aws:iam::123456789012:oidc-provider/issuer.example.org/clusters/demo'
terraform plan
```

Review the plan for unexpected changes. Changing the issuer URL forces
replacement and changes the ARN. Coordinate dependent trust policies before
removing the old registration to avoid interrupting federation. Audience,
tag and explicit thumbprint updates are in place and can affect access.

## Verification

From this directory, use Terraform 1.7+ for mock providers and install jq.
The `oidc-provider` CI job runs these checks without AWS credentials.

```sh
terraform fmt -check -recursive
terraform init -backend=false
terraform validate
terraform test
bash tests/check-plan.sh
terraform -chdir=examples/basic init -backend=false
terraform -chdir=examples/basic validate
```

The tests check mock state and planned actions. They do not exercise live
certificate retrieval, import or token exchange.

## Documentation

- [Example](examples/basic) and [changelog](../../CHANGELOG.md)
- [AWS registration API](https://docs.aws.amazon.com/IAM/latest/APIReference/API_CreateOpenIDConnectProvider.html)
- [AWS provider resource](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_openid_connect_provider)

<!-- BEGINNING OF PRE-COMMIT-TERRAFORM DOCS HOOK -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.3.0 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | >= 5.81.0, < 7.0 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_aws"></a> [aws](#provider\_aws) | >= 5.81.0, < 7.0 |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [aws_iam_openid_connect_provider.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_openid_connect_provider) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_client_id_list"></a> [client\_id\_list](#input\_client\_id\_list) | Explicit set of allowed client IDs (audiences). | `set(string)` | n/a | yes |
| <a name="input_issuer_url"></a> [issuer\_url](#input\_issuer\_url) | Exact HTTPS issuer URL from the token's iss claim, including any path. | `string` | n/a | yes |
| <a name="input_tags"></a> [tags](#input\_tags) | Tags for the IAM OIDC provider. | `map(string)` | `{}` | no |
| <a name="input_thumbprint_list"></a> [thumbprint\_list](#input\_thumbprint\_list) | Optional certificate thumbprints. Omit to let IAM retrieve the thumbprint on creation. | `list(string)` | `null` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_condition_key_prefix"></a> [condition\_key\_prefix](#output\_condition\_key\_prefix) | Issuer without https://, including its full path, for IAM condition keys. |
| <a name="output_provider_arn"></a> [provider\_arn](#output\_provider\_arn) | ARN of the IAM OIDC provider. |
<!-- END OF PRE-COMMIT-TERRAFORM DOCS HOOK -->
