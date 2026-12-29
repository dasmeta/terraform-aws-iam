# DMVP-11347 tasks

Run in order. Paths below are relative to modules/oidc-provider unless specified.

- [x] T001 Confirm source gap, provider floor and scope in research.md.
- [x] T002 [US1] Define versions.tf and test the path, tags, audiences, ARN and repeat plan in tests/provider.tftest.hcl.
- [x] T003 [US1] Implement the registration and outputs in main.tf, variables.tf and outputs.tf.
- [x] T004 [US2] Exercise invalid inputs and certificate overrides in tests/ and validate them in variables.tf.
- [x] T005 Add examples/basic, README.md, repository navigation, CHANGELOG.md and focused test CI.
- [x] T006 Format, validate, inspect plans and verify discovery and repeatability before review.
- [x] T007 [US2] Isolate thumbprint rotation, check retained state and exercise input limits in tests/.
- [x] T008 Align variable declarations with the module standards and recheck the provider floor and current release.
