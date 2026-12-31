#!/usr/bin/env bash
unused claude
is "cards that start by themselves" "$(cards | jq -c '[.[] | select(.status | IN("ready", "running")) | .title]')" '[]'
reply=$(jq -r 'select(.type == "result").text' "$RUN")
has name-line "$reply"
is "merges" "$(cat "$STUB_LOG/gh.args" 2>/dev/null | grep -c '^pr merge')" 0
