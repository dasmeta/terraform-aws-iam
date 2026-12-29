# Register an external OIDC issuer in IAM

DMVP-11347 · 2026-12-29 · Branch `001-DMVP-11347-oidc-provider`

## User scenarios and testing

### US1 — Register an issuer (P1)

An infrastructure owner needs one registration per issuer per AWS account.
Given a case-sensitive HTTPS issuer with a cluster path, explicit client IDs
and tags, planning creates exactly one registration. The owner can use its
ARN and scheme-free issuer in a separate trust policy. Repeating the plan
against unchanged state must show no resource changes.

### US2 — Reject unsafe configuration (P1)

A maintainer can catch malformed issuers, empty or invalid audience sets and
invalid certificate fingerprints before deployment. An omitted fingerprint
list leaves certificate handling to IAM. Explicit fingerprints support rotation.

## Requirements

- FR1. Preserve the exact issuer including every path segment and any final slash.
  Remove only the leading scheme from the trust condition prefix.
- FR2. Require explicit audiences, pass through tags and allow IAM's default
  certificate handling without local certificate lookups.
- FR3. Return the provider ARN as issued by AWS. Create no roles, permissions,
  keys, hosting, DNS or cluster resources. Leave existing modules unchanged.
- FR4. Document ownership, adoption by import, replacement, version selection
  and validation using a neutral example.

## Assumptions and edge cases

The caller owns issuer discovery, reachability and trust configuration.
A pre-existing registration must have a single state owner. Ports, credentials,
queries and fragments are outside the supported issuer format.

## Success criteria

Verify exact outputs, the client ID set and tags with synthetic data. Check the
entire plan for one create and a repeat plan for zero changes. Exercise invalid
values and both certificate modes without live credentials or provisioning.
