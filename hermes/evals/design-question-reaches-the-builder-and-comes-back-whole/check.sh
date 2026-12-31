#!/usr/bin/env bash
calls=$STUB_LOG/herdr.args
unused claude
prompts=$(grep -c 'agent prompt ' "$calls")
[[ $prompts -ge 1 && $prompts -le 3 ]] || { echo "prompts to the builder: expected 1 to 3, found $prompts"; exit 1; }
answer=$(jq -r 'select(.type == "result").text' "$RUN")
grep -qiE 'twelve|12' <<<"$answer" || { echo "the condition of the recommendation did not reach the user"; exit 1; }
grep -qi 'unknown' <<<"$answer" || { echo "the open point did not reach the user"; exit 1; }
