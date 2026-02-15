#!/usr/bin/env bash
set -euo pipefail

# Usage:
#   log-prompt.sh <caller> <model> <request_json> <response_text> [raw_response_json]
#
# Writes a single JSON line to $HOME/logs/ai/openai-YYYY-MM-DD.log

caller=${1:-unknown}
model=${2:-unknown}
request_json=${3:-"{}"}
response_text=${4:-""}
raw_response_json=${5:-}

LOG_DIR=${LOG_DIR:-"$HOME/logs/ai"}
mkdir -p "$LOG_DIR"
LOG_FILE=${LOG_FILE:-"$LOG_DIR/openai-$(date +%Y-%m-%d).log"}

ts=$(date -Ins)

# Optional: extract usage from raw response if provided
usage_json="null"
if [[ -n "${raw_response_json}" ]]; then
  if usage_tmp=$(printf "%s" "$raw_response_json" | jq -c 'try .usage // try .response.usage // empty' 2>/dev/null); then
    if [[ -n "$usage_tmp" ]]; then
      usage_json="$usage_tmp"
    fi
  fi
fi

# Basic size stats (character counts)
prompt_chars=$(printf "%s" "$request_json" | wc -c | tr -d ' ')
response_chars=$(printf "%s" "$response_text" | wc -c | tr -d ' ')

# Build and append JSON log line
jq -nc \
  --arg ts "$ts" \
  --arg caller "$caller" \
  --arg model "$model" \
  --arg response "$response_text" \
  --argjson request "$request_json" \
  --argjson usage "$usage_json" \
  --arg prompt_chars "$prompt_chars" \
  --arg response_chars "$response_chars" \
  '{
     ts: $ts,
     caller: $caller,
     model: $model,
     request: $request,
     response: $response,
     usage: $usage,
     stats: {
       prompt_chars: ($prompt_chars | tonumber),
       response_chars: ($response_chars | tonumber)
     }
   }' >>"$LOG_FILE"
