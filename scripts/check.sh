#!/usr/bin/env bash
# Checks that the skills and the plugin files are still correct. It reads the
# public docs, because a docs page can move or a model can retire with no
# change in this repository.
set -euo pipefail

cd "$(dirname "$0")/.."

for tool in jq curl; do
  command -v "$tool" >/dev/null || { echo "error: $tool is not installed" >&2; exit 1; }
done

DOCS="https://docs.reactor.inc"

failed=0
fail() { echo "FAIL  $1" >&2; failed=1; }

fetch() { curl -sS -L -m 30 --retry 2 "$@"; }
status() { fetch -o /dev/null -w '%{http_code}' "$1" || true; }

# Each skill folder has a SKILL.md whose name is the folder name, and the README
# lists the skill.
for dir in skills/*/; do
  name="$(basename "$dir")"
  file="${dir}SKILL.md"
  [ -f "$file" ] || { fail "$dir has no SKILL.md"; continue; }
  front="$(awk 'NR == 1 && $0 == "---" { on = 1; next } on && $0 == "---" { exit } on' "$file")"
  [ "$(sed -n 's/^name: *//p' <<<"$front")" = "$name" ] || fail "$file: name is not the folder name"
  grep -q '^description: *[^ ]' <<<"$front" || fail "$file: no description"
  grep -qF "(./skills/$name)" README.md || fail "README.md does not list $name"
done

# The three plugin files and the two server files agree.
# shellcheck source=scripts/same.sh
. scripts/same.sh
same '[.name, .version, .description, .author.name, .keywords]' \
  plugin.json .claude-plugin/plugin.json .cursor-plugin/plugin.json
same '.mcpServers | map_values(.url)' .mcp.json mcp.json

# Drafts and fresh pushes can legitimately be ahead of the deployed website.
if [ "${GITHUB_EVENT_NAME:-}" = schedule ]; then
  . scripts/published.sh
  published reactor-deploy
  published reactor-sdk
fi

# Each link in a skill opens. An MCP address refuses a plain request, and an
# address with <...> in it is a pattern, so those are not requested.
urls="$(grep -rhoE "https?://[^])[:space:]\"'\`]+" skills | sed -E 's/[.,;:]+$//' | sort -u)"
while read -r url; do
  case "$url" in
    *"<"* | https://mcp.reactor.inc/mcp | "$DOCS/mcp") continue ;;
  esac
  code="$(status "$url")"
  [ "$code" = 200 ] || fail "$url answers $code"
done <<<"$urls"

# No skill links the docs of a retired model. The docs put a warning at the top
# of a retired model's overview page.
models="$(grep -oE "$DOCS/model-api-reference/[a-z0-9-]+/" <<<"$urls" | sort -u || true)"
while read -r model; do
  [ -n "$model" ] || continue
  page="$(fetch "${model}overview.md" || true)"
  if awk 'NR <= 40 && /was retired on/ { found = 1 } END { exit !found }' <<<"$page"; then
    fail "${model} is the docs folder of a retired model"
  fi
done <<<"$models"

[ "$failed" = 0 ] && echo "ok    skills, plugin files, links and models"
exit "$failed"
