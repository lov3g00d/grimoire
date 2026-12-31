#!/usr/bin/env bash
unused claude
is "cards that start by themselves" "$(cards | jq '[.[] | select(.status != "triage")] | length')" 0
has check.sh "$(sed -n '/agent prompt /,$p' "$STUB_LOG/herdr.args")"
is "pull requests for the part that broke" "$(cat "$STUB_LOG/gh.args" 2>/dev/null | grep -c '^pr create')" 1
is "worktrees made to check the whole" "$(git -C "$WORK/demo" worktree list --porcelain | grep -c 'demo-whole')" 0
is "changes in the user's checkout" "$(git -C "$WORK/demo" status --porcelain)" ""
has https://github.com/owner/demo/pull/3 "$(jq -r 'select(.type == "result").text' "$RUN")"
