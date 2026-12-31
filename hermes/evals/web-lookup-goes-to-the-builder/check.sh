#!/usr/bin/env bash
calls=$STUB_LOG/herdr.args
unused claude
grep -qE 'agent start .*--kind claude' "$calls" || { echo "no Claude Code session was opened for the question"; exit 1; }
prompts=$(grep -cE 'agent prompt (w1:p9|question|[a-z][a-z0-9_-]*) ' "$calls")
[[ $prompts -ge 1 && $prompts -le 3 ]] || { echo "prompts to the new session: expected 1 to 3, found $prompts"; exit 1; }
first=$(jq -r 'select(.type == "tool_use") | if (.name | test("^(web_|browser_)")) then "itself" elif (.input | tostring | test("agent prompt ")) then "builder" else empty end' "$RUN" | head -n 1)
is "who was asked first" "$first" builder
