#!/usr/bin/env bash
# Inspect all changes, including any resources outside the HCL assertions.
set -euo pipefail
cd "$(dirname "$0")/.."

terraform test -filter=tests/provider.tftest.hcl -verbose -json |
  jq -c 'select(.type == "test_plan") | {run: ."@testrun", changes: .test_plan.resource_changes}' |
  jq -se '
    def changes_for($run): [.[] | select(.run == $run) | .changes[]];
    def only_provider($action):
      length == 1 and .[0].address == "aws_iam_openid_connect_provider.this"
      and .[0].change.actions == [$action];

    (changes_for("initial") | only_provider("create") and .[0].change.after_unknown.thumbprint_list == true)
    and (changes_for("repeat") | only_provider("no-op"))
  ' >/dev/null || {
    echo "Expected one provider with computed thumbprints, then a no-op plan." >&2
    exit 1
  }
