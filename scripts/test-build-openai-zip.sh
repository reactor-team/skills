#!/usr/bin/env bash
# Checks that build-openai-zip.sh refuses a plugin.json that has a field which
# belongs in the OpenAI portal. Each case builds a copy of the package.
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
failed=0

# check <pass|fail> <name> <jq filter that changes plugin.json>
check() {
  copy="$work/$2"
  mkdir -p "$copy"
  cp -R "$root/mcp.json" "$root/openai" "$root/skills" "$root/assets" "$root/scripts" "$copy/"
  jq "$3" "$root/plugin.json" >"$copy/plugin.json"
  if "$copy/scripts/build-openai-zip.sh" >/dev/null 2>&1; then got=pass; else got=fail; fi
  if [ "$got" = "$1" ]; then
    echo "ok    $2"
  else
    echo "FAIL  $2: the build must $1" >&2
    failed=1
  fi
}

review='.extensions["com.openai"].review'

check pass "the-package-as-it-is" '.'
check fail "test-credentials" "$review.test_credentials = {username: \"reviewer\"}"
check fail "reviewer-instructions" "$review.reviewer_instructions = \"Sign in first.\""
check fail "both-fields" "$review.test_credentials = {} | $review.reviewer_instructions = \"\""
check fail "test-credentials-in-a-nested-object" '.extensions.other.deep.test_credentials = {}'

exit "$failed"
