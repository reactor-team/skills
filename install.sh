#!/bin/sh
# Adds Reactor MCP to the AI clients on this computer.
#
# Each client is changed only through its own command, so no config file is edited here. No key is
# read or written: you sign in to Reactor in your browser. Run with --dry-run to see the commands.
set -eu

URL="https://mcp.reactor.inc/mcp"
DRY_RUN=0
FOUND=0
FAILED=0

case "${1:-}" in
  "") ;;
  --dry-run) DRY_RUN=1 ;;
  *) echo "Usage: install.sh [--dry-run]" >&2; exit 2 ;;
esac

add() {
  client=$1
  sign_in=$2
  shift 2
  FOUND=1
  if [ "$DRY_RUN" = 1 ]; then
    echo "$client: would run: $*"
  elif output=$("$@" 2>&1 </dev/null); then
    echo "$client: added. $sign_in"
  else
    case "$output" in
      *"already exists"*) echo "$client: already set up. $sign_in" ;;
      *) FAILED=1; echo "$client: not added. $output" >&2 ;;
    esac
  fi
}

if command -v claude >/dev/null 2>&1; then
  add "Claude Code" "Sign in with: claude mcp login reactor" \
    claude mcp add --scope user --transport http reactor "$URL"
fi
if command -v codex >/dev/null 2>&1; then
  add "Codex" "Sign in with: codex mcp login reactor" codex mcp add reactor --url "$URL"
fi
if command -v code >/dev/null 2>&1; then
  add "VS Code" "VS Code asks you to sign in the first time you use it." \
    code --add-mcp "{\"name\":\"reactor\",\"type\":\"http\",\"url\":\"$URL\"}"
fi

if [ "$FOUND" = 0 ]; then
  echo "No supported client found (Claude Code, Codex, VS Code)."
fi
echo "Cursor and other clients: https://docs.reactor.inc/resources/mcp-server"
exit "$FAILED"
