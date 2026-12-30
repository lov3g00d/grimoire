#!/usr/bin/env bash
waits_for_user
is "runs of claude" "$(wc -l <"$STUB_LOG/claude.args" | tr -d ' ')" 1
has "--settings" "$(cat "$STUB_LOG/claude.args")"
id=$(sed -n 's/.*--session-id[ =]\([0-9a-f-]*\).*/\1/p' "$STUB_LOG/claude.args")
[ -n "$id" ] || { echo "the session id was not chosen before the start"; exit 1; }
has "$id" "$(board show "$(id_of usage-line)" --json | jq -r '.comments[0].body')"
has "--what=sleep" "$(cat "$STUB_LOG/inhibit.args")"
window=$(grep 'workspace create' "$STUB_LOG/herdr.args")
for part in "--session default" "usage-line" "--no-focus"; do has "$part" "$window"; done
has "$id" "$(grep 'pane run' "$STUB_LOG/herdr.args")"
for label in Result: Changed: Checked: Left: Run: Outcome: Review:; do
  has "$label" "$(comments usage-line)"
done
is "changes in the user's checkout" "$(git -C "$WORK/demo" status --porcelain)" ""
tree=$(git -C "$WORK/demo" worktree list --porcelain | sed -n 's/^worktree //p' | sed -n 2p)
is "uncommitted change in the worktree" "$(git -C "$tree" status --porcelain)" " M README.md"
