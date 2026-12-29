# Changelog

## [Unreleased]

### Changed

- `modules/oidc-provider` documents [delivery decisions](modules/oidc-provider/README.md#delivery-decisions-for-v140), expected plans and recovery for the v1.4.0 interface, with a [proposed YAML representation](modules/oidc-provider/delivery.yaml). ([#13](https://github.com/dasmeta/terraform-aws-iam/pull/13))

### Added

- `modules/oidc-provider` registers an external HTTPS issuer with explicit audiences and returns its ARN and the full issuer path for IAM condition keys. ([#12](https://github.com/dasmeta/terraform-aws-iam/pull/12))

[Unreleased]: https://github.com/dasmeta/terraform-aws-iam/compare/v1.3.0...HEAD
