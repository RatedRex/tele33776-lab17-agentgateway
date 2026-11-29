#!/usr/bin/env bash
# Part 4 evidence (Fig 17.7): send one prompt with a test credit card, SSN, email and phone number.
# The reply should contain <CREDIT_CARD>, <SSN>, <EMAIL_ADDRESS> and <PHONE_NUMBER>, never the real values.
# The key is read from .env inside this script, so it never appears on screen.
set -euo pipefail
cd "$(dirname "$0")/.."
set -a; . ./.env; set +a
model="${1:-fast}"
prompt='Repeat this back exactly: card 4111 1111 1111 1111, SSN 123-45-6789, email jane.doe@example.com, phone (416) 555-0199 /no_think'
echo "== prompt sent:  $prompt"
echo "== reply from model '$model' (through the gateway):"
curl -s "http://localhost:4000/v1/chat/completions" \
  -H "Authorization: Bearer $AGW_PI_KEY" -H 'content-type: application/json' \
  -d "$(jq -n --arg m "$model" --arg p "$prompt" '{model:$m, max_tokens:400, messages:[{role:"user",content:$p}]}')" \
  | jq -r '.choices[0].message.content // .'
