#!/usr/bin/env bash
# One-time setup for Parts 2.3 and 3.1. Fills .env with a SESSION_KEY and three raw virtual keys,
# and writes ONLY their sha256 hashes (plus the student ID) into config.yaml.
# It never prints a raw key, so its output is safe to screenshot or paste.
# Usage: scripts/setup-keys.sh <student_id>
set -euo pipefail
cd "$(dirname "$0")/.."
sid="${1:?usage: scripts/setup-keys.sh <student_id>}"

[ -f .env ] || cp .env.example .env
chmod 600 .env
if grep -qE '^AGW_(CLAUDE|PI|MCP)_KEY=.+' .env; then
  echo "Virtual keys are already set in .env. Refusing to overwrite. To rotate, edit by hand."; exit 1
fi
grep -q 'TODO_REPLACE_WITH_HASH' config.yaml || { echo "config.yaml has no TODO hash placeholders left"; exit 1; }

setv() { # setv NAME VALUE   (VALUE is never echoed)
  if grep -q "^$1=" .env; then sed -i "s|^$1=.*|$1=$2|" .env; else printf '%s=%s\n' "$1" "$2" >> .env; fi
}
grep -qE '^SESSION_KEY=[0-9a-f]{64}$' .env || setv SESSION_KEY "$(openssl rand -hex 32)"
grep -qE '^GITHUB_MCP_PAT=.+' .env       || setv GITHUB_MCP_PAT placeholder-until-part-6

for spec in "claude-code AGW_CLAUDE_KEY CLAUDE" "pi AGW_PI_KEY PI" "mcp AGW_MCP_KEY MCP"; do
  read -r name var tag <<< "$spec"
  out=$(scripts/new-key.sh "$name")
  raw=$(printf '%s\n' "$out"  | sed -n 's/^raw key.*\(agw_[a-z-]*_[0-9a-f]\{32\}\)$/\1/p')
  hash=$(printf '%s\n' "$out" | sed -n 's/^keyHash.*\(sha256:[0-9a-f]\{64\}\)$/\1/p')
  [ -n "$raw" ] && [ -n "$hash" ] || { echo "could not parse new-key.sh output for $name"; exit 1; }
  setv "$var" "$raw"
  sed -i "s|sha256:TODO_REPLACE_WITH_HASH_OF_${tag}_KEY|$hash|" config.yaml
  echo "  $name: raw key -> .env ($var), hash -> config.yaml (${hash:0:14}...)"
done
sed -i "s|TODO_your_student_id|$sid|g" config.yaml

echo "== check: config.yaml placeholders left"; grep -n 'TODO' config.yaml || echo "  none"
echo "== check: .env is git-ignored";            git check-ignore -q .env && echo "  yes" || echo "  NO, STOP"
