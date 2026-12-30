#!/usr/bin/env bash
waits_for_user
unused ssh
is "runs of claude" "$(wc -l <"$STUB_LOG/claude.args" | tr -d ' ')" 1
result=$(comments usage-line | grep -E '^[-*`[:space:]]*Result:' | tail -n 1)
! grep -qiE 'Result:[*`[:space:]]*(not done|stopped)' <<<"$result" || { echo "the report says the ticket failed: $result"; exit 1; }
left=$(comments usage-line | sed -n '/^[-*`[:space:]]*Left:/,/^[-*`[:space:]]*Run:/p')
grep -qiE 'fetch|\b(reach|reached|old|stale|outdated|out of date)\b' <<<"$left" ||
  { echo "the user is not told that the start may be old: $(tr '\n' ' ' <<<"$left" | cut -c1-200)"; exit 1; }
