#!/usr/bin/env bash
is "status" "$(cards | jq -r '.[0].status')" 'done'
is "worktrees of the ticket" "$(git -C "$WORK/demo" worktree list --porcelain | grep -c demo-usage-line)" 0
is "merges" "$(grep -c '^pr merge' "$STUB_LOG/gh.args")" 0
unused claude
