#!/usr/bin/env bash
# Part 7.2 step 4 (Fig 17.19): hand-check one request's cost against the gateway's number.
#   scripts/cost-check.sh <ollama_tag> <input_tokens> <output_tokens> [gateway_cost_usd]
#   scripts/cost-check.sh --last     show token/cost fields from recent priced log lines, to pick one
set -euo pipefail
cd "$(dirname "$0")/.."
if [ "${1:-}" = --last ]; then
  # Field names in the JSON log are not verified for v1.7; this prints every field that looks relevant.
  tail -n 400 logs/agentgateway.log | jq -Rc 'fromjson? | select(type=="object")
    | with_entries(select(.key | test("token|cost|model|key_name|user"; "i")))
    | select(length > 3)' | tail -n 5
  exit 0
fi
tag="$1"; in_t="$2"; out_t="$3"; gw="${4:-}"
read -r p_in p_out < <(jq -r --arg m "$tag" '.providers.ollama.models[$m].rates | "\(.input) \(.output)"' costs/local-model-costs.json)
[ "$p_in" != null ] || { echo "no price for $tag in costs/local-model-costs.json"; exit 1; }
awk -v i="$in_t" -v o="$out_t" -v pi="$p_in" -v po="$p_out" -v gw="$gw" -v m="$tag" 'BEGIN {
  ci = i*pi/1000000; co = o*po/1000000; t = ci+co
  printf "Model %s: input %s USD/1M, output %s USD/1M\n", m, pi, po
  printf "input : %d x %s / 1,000,000 = %.8f\n", i, pi, ci
  printf "output: %d x %s / 1,000,000 = %.8f\n", o, po, co
  printf "total : %.8f USD\n", t
  if (gw != "") printf "gateway reported: %s USD  (difference %.8f)\n", gw, gw - t
}'
