#!/usr/bin/env bash
# Checks that the comparison in check.sh fails when a file is missing, empty or
# different, and passes on the files as they are.
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
failed=0
filter='.mcpServers | map_values(.url)'

fail() { same_failed=1; }
. "$root/scripts/same.sh"

# check <pass|fail> <name> <file> <file>
check() {
  same_failed=0
  same "$filter" "$3" "$4"
  if [ "$same_failed" = 0 ]; then got=pass; else got=fail; fi
  if [ "$got" = "$1" ]; then
    echo "ok    $2"
  else
    echo "FAIL  $2: the comparison must $1" >&2
    failed=1
  fi
}

: >"$work/empty.json"
echo '{}' >"$work/no-servers.json"
echo '{"mcpServers": {}}' >"$work/no-entries.json"
echo '[]' >"$work/array.json"
jq '.mcpServers.reactor.url = "https://example.com/mcp"' "$root/mcp.json" >"$work/other-url.json"

check pass "the-files-as-they-are" "$root/.mcp.json" "$root/mcp.json"
check fail "missing-file" "$work/none.json" "$root/mcp.json"
check fail "empty-file" "$work/empty.json" "$root/mcp.json"
check fail "both-without-servers" "$work/no-servers.json" "$work/no-servers.json"
check fail "both-without-entries" "$work/no-entries.json" "$work/no-entries.json"
check fail "not-an-object" "$work/array.json" "$root/mcp.json"
check fail "different-url" "$work/other-url.json" "$root/mcp.json"

# A matching file, a stale file and a failed download with matching partial output.
(
  cd "$work"
  . "$root/scripts/published.sh"
  mkdir -p skills/example
  printf 'current\n' > skills/example/SKILL.md
  GITHUB_SHA=fixture
  for mode in match stale interrupted; do
    fetch() {
      if [ "$mode" = stale ]; then printf 'current'; else printf 'current\n'; fi
      [ "$mode" != interrupted ]
    }
    same_failed=0
    published example
    if [ "$mode" = match ]; then [ "$same_failed" = 0 ]; else [ "$same_failed" = 1 ]; fi
    echo "ok    published-$mode"
  done
)

exit "$failed"
