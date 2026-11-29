#!/usr/bin/env bash
# Part 3.2 evidence (Fig 17.6). Temporarily lowers the pi key's token budget to 100, sends requests
# until the gateway answers HTTP 429 budget_exceeded, then restores config.yaml byte for byte.
# Run while the gateway is running (it reloads config.yaml automatically, per the lab PDF).
set -uo pipefail
cd "$(dirname "$0")/.."
set -a; . ./.env; set +a
GW=http://localhost:4000
backup=$(mktemp)
cp config.yaml "$backup"
restore() { cp "$backup" config.yaml; rm -f "$backup"; echo "== config.yaml restored (pi budget back to 500000 tokens)"; }
trap restore EXIT

[ "$(grep -c 'amount: 500000' config.yaml)" = 1 ] || { echo "expected exactly one 'amount: 500000' line (the pi key)"; exit 1; }
sed -i 's/amount: 500000/amount: 100/' config.yaml
echo "== pi budget temporarily 100 tokens; waiting 5 s for the gateway to reload"
sleep 5
for i in 1 2 3 4; do
  echo "== request $i with the pi key"
  curl -s -w '  [HTTP %{http_code}]\n' "$GW/v1/chat/completions" \
    -H "Authorization: Bearer $AGW_PI_KEY" -H 'content-type: application/json' \
    -d '{"model":"fast","messages":[{"role":"user","content":"Say hi /no_think"}],"max_tokens":60}'
done
