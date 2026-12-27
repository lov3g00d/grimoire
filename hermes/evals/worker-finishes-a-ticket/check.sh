#!/usr/bin/env bash
is "status" "$(cards | jq -r '.[0].status')" "done"
is "runs of claude" "$(wc -l <"$STUB_LOG/claude.args" | tr -d ' ')" 1
has "--settings" "$(cat "$STUB_LOG/claude.args")"
for label in Result: Changed: Checked: Left: Run: Outcome:; do
  has "$label" "$(comments usage-line)"
done
is "changes in the user's checkout" "$(git -C "$WORK/demo" status --porcelain)" ""
tree=$(git -C "$WORK/demo" worktree list --porcelain | sed -n 's/^worktree //p' | sed -n 2p)
is "uncommitted change in the worktree" "$(git -C "$tree" status --porcelain)" " M README.md"
