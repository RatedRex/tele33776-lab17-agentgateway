#!/usr/bin/env bash
# Secrets check for the README "Secrets handling" section. Searches the WHOLE git history.
# The token patterns are split into pieces so this file does not match itself once committed.
set -uo pipefail
cd "$(dirname "$0")/.."
fail=0
P1="github""_pat_"; P2="gh""p_"; P3="agw_[a-z-]+_[0-9a-f]{32}"

echo "== 1. Token patterns anywhere in history (the PDF's check)"
if git log --all -p | grep -nE "$P1|$P2|$P3"; then fail=1; else echo "clean"; fi

echo "== 2. Files that must never have been committed"
bad=$(git log --all --name-only --pretty=format: | sort -u \
      | grep -E '(^|/)\.env$|^data/|^logs/|\.db(-shm|-wal)?$|\.pem$|\.key$|(^|/)\.mcp\.json$' || true)
[ -z "$bad" ] && echo "clean" || { echo "$bad"; fail=1; }

echo "== 3. Any real value from .env present in history"
if [ -f .env ]; then
  while IFS='=' read -r k v; do
    [[ -z "$k" || "$k" == \#* || ${#v} -lt 12 || "$v" == placeholder* ]] && continue
    git log --all -p | grep -qF -- "$v" && { echo "LEAK: the value of $k is in history"; fail=1; }
  done < .env
  [ $fail = 0 ] && echo "clean"
fi

echo "== 4. What is staged right now"; git diff --cached --stat
echo; [ $fail = 0 ] && echo "HISTORY CHECK: CLEAN" || echo "HISTORY CHECK: FAILED (rotate the secret, see the PDF golden rule)"
exit $fail
