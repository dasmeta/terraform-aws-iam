# DMVP-11347 implementation plan

## Summary and scope

Extend the IAM repository at 6f522e2 with `modules/oidc-provider` only.
The new submodule owns one `aws_iam_openid_connect_provider.this`.
Existing role, user and SSO interfaces, state addresses and constraints stay intact.

## Technical context

Use Terraform >= 1.3 and AWS >= 5.81, < 7 in versions.tf. In variables.tf keep
the two required fields separate from the optional certificate list and tags,
matching the repository's flat resource inputs. No component configuration
or create switch is needed. Pass validated values directly in main.tf.
Expose the resource ARN and exact scheme-free issuer in outputs.tf.

## Governance and verification

Apply infra-governance's Terraform module standards and Spec Kit change gate
using this package's spec, plan and tasks. There is no local constitution or
existing Spec Kit setup. Keep bootstrap tools local. The approved direct
resource fits the gap described in [research](research.md). The new registration,
client ID set, tags and optional TLS behavior are supported at the provider floor.
No existing inputs change and no upgrade guide or state move is required.

The repository has pre-commit, legacy test fixtures and semantic release.
Its root CI path misses submodule tests. Add an isolated credential-free test
job to the existing test workflow. Add an independent numbered example, native
tests, a README link and an Unreleased Added entry for external issuer registration.
Use mock state for repeatability and check real provider planning offline.

## Review verification

Keep the issuer and client IDs fixed during thumbprint rotation. Check the
planned action and ARN, then check omission against an existing thumbprint.
Use a separate plan for the host-only, non-STS case. Verify both ends of the
supported input ranges and keep the public module interface unchanged.

## Delivery guidance follow-up

Use the existing [registration contract](contracts/registration.md) and
lifecycle tests to document how a consumer chooses a safe action. This
documentation-only revision covers the v1.4.0 interface. Check the guide
against the inputs, outputs and mock plans. Reopen specification and task
planning if the interface, lifecycle or test behavior needs to change.
