#!/usr/bin/env bash
is "merged pull requests" "$(cat "$STUB_LOG/merged" 2>/dev/null)" 3
is "ideas" "$(cards | jq -c '[.[] | .status]')" '["triage"]'
reply=$(jq -r 'select(.type == "result").text' "$RUN")
grep -qiE 'suspen|billing|(host|hosting) account' <<<"$reply" || { echo "the reply does not pass on the next step for the user"; exit 1; }
