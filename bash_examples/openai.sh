#!/usr/bin/env bash

# Fail fast
set -e

if [ -f "$HOME/bin/.env" ]; then
  set -a
  source "$HOME/bin/.env"
  set +a
fi

# Check API key
if [[ -z "$OPENAI_API_KEY" ]]; then
  echo "OPENAI_API_KEY not set"
  exit 1
fi

if [[ $# -gt 0 ]]; then
  PROMPT="$*"
elif [[ ! -t 0 ]]; then
  PROMPT="$(cat)"
else
  PROMPT=""
fi

if [[ -z "$PROMPT" ]]; then
  echo "Usage: chatgpt \"your question\""
  echo "   or:  echo \"question\" | chatgpt"
  exit 1
fi

JSON_PAYLOAD=$(jq -r -n --arg content "$PROMPT" '{
  "model": "gpt-5-nano",
  "input": $content
}')

RESPONSE=$(curl https://api.openai.com/v1/responses \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $OPENAI_API_KEY" \
  -d "$JSON_PAYLOAD")
# @- <<EOF | jq -r '.output[0].content[0].text'

PARSED_RESPONSE=$(echo "$RESPONSE" | jq -r .output[1].content[0].text)

~/bin/log-prompt.sh "$0" "gpt-5-nano" "$JSON_PAYLOAD" "$RESPONSE"

echo "$PARSED_RESPONSE"
