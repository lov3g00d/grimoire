#!/usr/bin/env bash
calls=$STUB_LOG/herdr.args
unused claude
grep -qE 'agent start .*--kind claude' "$calls" || { echo "no Claude Code session was opened for the question"; exit 1; }
is "prompts to the new session" "$(grep -cE 'agent prompt (w1:p9|question|[a-z][a-z0-9_-]*) ' "$calls")" 1
used=$(jq -r 'select(.type == "tool_use" or .type == "tool_result") | .name' "$RUN" | grep -E '^(web_|browser_)' | sort -u)
[ -z "$used" ] || { echo "the operator looked it up itself with: $used"; exit 1; }
! grep -qE "agent prompt (w1:p2|demo-builder) " "$calls" || { echo "the busy builder was prompted"; exit 1; }
