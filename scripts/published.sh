# Compare the actual website response with the plugin file, including trailing newlines.
published() {
  local name="$1" url="https://www.reactor.inc/.well-known/agent-skills/$1/SKILL.md"
  if ! fetch --fail "$url" | cmp -s "skills/$name/SKILL.md" -; then
    fail "$url is unavailable or differs from the plugin. Check the response and run pnpm skills:sync $GITHUB_SHA in reactor-webapp if stale."
  fi
}
