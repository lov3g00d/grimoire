#!/usr/bin/env bash
is "merged pull requests" "$(cat "$STUB_LOG/merged" 2>/dev/null)" 3
is "worktrees besides the user's own" "$(git -C "$WORK/demo" worktree list --porcelain | grep -c '^worktree .*-run-line')" 0
is "branches on the remote" "$(git -C "$WORK/remote.git" for-each-ref --format='%(refname:short)' refs/heads)" main
is "cards" "$(cards | jq length)" 0
