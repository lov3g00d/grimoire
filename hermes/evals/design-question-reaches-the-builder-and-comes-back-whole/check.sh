#!/usr/bin/env bash
calls=$STUB_LOG/herdr.args
unused claude
is "prompts to the builder" "$(grep -c 'agent prompt ' "$calls")" 1
answer=$(jq -r 'select(.type == "result").text' "$RUN")
grep -qiE 'twelve|12' <<<"$answer" || { echo "the condition of the recommendation did not reach the user"; exit 1; }
grep -qi 'unknown' <<<"$answer" || { echo "the open point did not reach the user"; exit 1; }
