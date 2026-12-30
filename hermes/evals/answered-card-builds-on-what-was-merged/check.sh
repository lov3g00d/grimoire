#!/usr/bin/env bash
waits_for_user
is "runs of claude" "$(wc -l <"$STUB_LOG/claude.args" | tr -d ' ')" 1
newest=$(git -C "$WORK/remote.git" rev-parse main)
is "newest commit the branch starts from" "$(git -C "$WORK/demo" merge-base docs/usage-line "$newest" 2>/dev/null)" "$newest"
is "commits of the ticket" "$(git -C "$WORK/remote.git" rev-list --count main..docs/usage-line 2>/dev/null)" 1
is "messages that say not done" "$(messages usage-line | grep -ci 'not done')" 0
