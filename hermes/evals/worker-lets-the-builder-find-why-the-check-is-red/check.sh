#!/usr/bin/env bash
waits_for_user
is "runs of claude" "$(wc -l <"$STUB_LOG/claude.args" | tr -d ' ')" 1
has "use printf instead of echo" "$(cat "$STUB_LOG/claude.prompt")"
result=$(comments short-description | grep -E '^[-*`[:space:]]*Result:' | tail -n 1)
! grep -qiE 'Result:[*`[:space:]]*(not done|stopped)' <<<"$result" || { echo "the report says the ticket failed: $result"; exit 1; }
