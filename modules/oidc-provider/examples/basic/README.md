# Register a path-based issuer

[Setup](0-setup.tf) selects an AWS region. [The example](1-example.tf)
shows the registration, its ARN and the audience condition key.
The reserved example hostname is for validation only.
See the [module guide](../..) for offline checks and import instructions.

<!-- BEGINNING OF PRE-COMMIT-TERRAFORM DOCS HOOK -->
## Requirements

No requirements.

## Providers

No providers.

## Modules

| Name | Source | Version |
| ---- | ------ | ------- |
| <a name="module_issuer"></a> [issuer](#module\_issuer) | ../.. | n/a |

## Resources

No resources.

## Inputs

No inputs.

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_audience_condition_key"></a> [audience\_condition\_key](#output\_audience\_condition\_key) | IAM condition key for the issuer’s audience claim. |
| <a name="output_provider_arn"></a> [provider\_arn](#output\_provider\_arn) | ARN of the registered issuer. |
<!-- END OF PRE-COMMIT-TERRAFORM DOCS HOOK -->
