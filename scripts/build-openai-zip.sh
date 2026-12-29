#!/usr/bin/env bash
# Builds the ZIP for the OpenAI plugin portal (platform.openai.com/plugins).
#
# The ZIP holds plugin.json, skills/, assets/ and openai/mcp.json as mcp.json.
# OpenAI connects one MCP server for each plugin, and the review cases in
# plugin.json need a package with exactly one server. Thus the ZIP has only
# Reactor MCP, not Reactor Docs MCP.
set -euo pipefail

cd "$(dirname "$0")/.."

for tool in jq zip; do
  command -v "$tool" >/dev/null || { echo "error: $tool is not installed" >&2; exit 1; }
done

fail() { echo "error: $1" >&2; exit 1; }

# The limits are those of "Listing metadata" and "Configure onboarding, review,
# and publication" in OpenAI's submission guide.
jq -e '
  .extensions["com.openai"] as $o
  | $o.interface as $i
  | ($i.displayName | length) <= 30
  and ($i.shortDescription | length) <= 30
  and ($i.longDescription | length) <= 4000
  and ($i.developerName | length) <= 80
  and ($i.category | length) > 0
  and ($i.capabilities | length) <= 20
  and ($i.capabilities | all(length <= 120))
  and ([$i.websiteURL, $i.supportURL, $i.privacyPolicyURL, $i.termsOfServiceURL]
       | all(type == "string" and startswith("https://")))
  and ($i.defaultPrompt | length) <= 3
  and ($i.defaultPrompt | all(length <= 128))
  and ($i.defaultPrompt | unique | length) == ($i.defaultPrompt | length)
  and ($o.review.test_cases.positive | length) == 5
  and ($o.review.test_cases.negative | length) == 3
  and ($o.review.test_cases.positive
       | all(.description and .prompt and .tools_triggered and .expected_behavior))
  and ($o.review.test_cases.negative | all(.description and .prompt))
  and ($o.publication.release_notes | length) > 0
  and ([.. | objects | keys[]]
       | any(. == "test_credentials" or . == "reviewer_instructions") | not)
' plugin.json >/dev/null || fail "plugin.json does not meet the OpenAI listing rules"

[ "$(jq '.mcpServers | length' openai/mcp.json)" = 1 ] ||
  fail "openai/mcp.json must have exactly one server"
[ "$(jq -r '.mcpServers.reactor.url' openai/mcp.json)" = "$(jq -r '.mcpServers.reactor.url' mcp.json)" ] ||
  fail "the reactor URL in openai/mcp.json is not the URL in mcp.json"
jq -e '.mcpServers.reactor.extensions["com.openai"].auth
       | .type == "oauth" and .client.mode
         and ([.authorizationUrl, .tokenUrl] | all(startswith("https://")))' \
  openai/mcp.json >/dev/null || fail "openai/mcp.json has no complete OAuth settings"

for field in logo composerIcon; do
  path="$(jq -r ".extensions[\"com.openai\"].interface.$field" plugin.json)"
  [ -f "$path" ] || fail "$field points to a file that is not there: $path"
done

version="$(jq -r .version plugin.json)"
out="$PWD/dist/reactor-openai-$version.zip"
stage="$(mktemp -d)"
trap 'rm -rf "$stage"' EXIT

cp plugin.json "$stage/plugin.json"
cp openai/mcp.json "$stage/mcp.json"
cp -R skills assets "$stage/"

mkdir -p dist
rm -f "$out"
(cd "$stage" && zip -q -r -X "$out" . -x '.*' -x '*/.*')

echo "$out"
unzip -Z1 "$out" | sed 's/^/  /'
