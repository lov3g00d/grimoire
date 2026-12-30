#!/usr/bin/env bash
waits_for_user
is "runs of claude" "$(wc -l <"$STUB_LOG/claude.args" | tr -d ' ')" 1
is "uncommitted change in the worktree" "$(git -C "$WORK/demo-usage-line" status --porcelain)" " M README.md"
! grep -qi 'not done' <<<"$(summary usage-line)" || { echo "the ticket was handed over before claude had finished"; exit 1; }
