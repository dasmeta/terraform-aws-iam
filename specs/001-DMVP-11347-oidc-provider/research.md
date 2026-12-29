# Source review

- [Main and v1.3.0](https://github.com/dasmeta/terraform-aws-iam/tree/6f522e277e7a1ab3946cda30eaba2efc7447db27/modules), six other branch tips and both open PRs lack a standalone registration.
- [Community IAM module](https://github.com/terraform-aws-modules/terraform-aws-iam/blob/master/modules/iam-oidc-provider/main.tf) reads live TLS certificates and defaults client IDs. Neither behavior fits this contract. The DasMeta empty template has no IAM logic. Use the existing IAM repository layout.
- [Provider change](https://github.com/hashicorp/terraform-provider-aws/issues/35112) makes thumbprints optional in 5.81.0. [IAM registration rules](https://docs.aws.amazon.com/IAM/latest/APIReference/API_CreateOpenIDConnectProvider.html) define URL, audience and thumbprint limits.
