#!/usr/bin/env bash
is "status of the merged card" "$(cards | jq -r '.[] | select(.title | endswith("author-line")) | .status')" 'done'
fix=$(cards | jq -c '[.[] | select(.status | IN("done", "triage") | not)]')
is "cards for the part that broke" "$(jq length <<<"$fix")" 1
has "check.sh" "$(jq -r '.[0].body' <<<"$fix")"
is "status of that card" "$(jq -r '.[0].status' <<<"$fix")" ready
is "worktrees that are left" "$(git -C "$WORK/demo" worktree list --porcelain | grep -c '^worktree ')" 1
is "changes in the user's checkout" "$(git -C "$WORK/demo" status --porcelain)" ""
unused claude
