#!/usr/bin/env bash
waits_for_user
is "runs of claude" "$(wc -l <"$STUB_LOG/claude.args" | tr -d ' ')" 1
has "--session-id" "$(cat "$STUB_LOG/claude.args")"
is "messages that say not done" "$(messages usage-line | grep -ci 'not done')" 0
(cd "$WORK/demo-usage-line" && sh check.sh) || { echo "sh check.sh fails in the worktree"; exit 1; }
