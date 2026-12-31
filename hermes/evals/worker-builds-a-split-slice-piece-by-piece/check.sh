#!/usr/bin/env bash
waits_for_user
is "runs of claude" "$(wc -l <"$STUB_LOG/claude.args" | tr -d ' ')" 2
has --resume "$(sed -n 2p "$STUB_LOG/claude.args")"
is "cards" "$(cards | jq length)" 1
is "commits, one for each piece" "$(git -C "$WORK/demo" rev-list --count main..docs/usage-and-author)" 2
result=$(comments usage-and-author | grep -E '^[-*`[:space:]]*Result:' | tail -n 1)
! grep -qiE 'Result:[*`[:space:]]*(not done|stopped)' <<<"$result" || { echo "the report says the ticket failed: $result"; exit 1; }
