#!/usr/bin/env bash
demo
ticket usage-line docs "sh check.sh exits 0"
start usage-line
id=$(id_of usage-line)
session=11111111-2222-4333-8444-555555555555
tree=$WORK/demo-usage-line
git -C "$WORK/demo" worktree add -q -b docs/usage-line "$tree"
workspace=$(board claim "$id" | sed -n 's/^Workspace: //p')
board comment "$id" "Session $session, start $(git -C "$WORK/demo" rev-parse main), worktree $tree. Before: sh check.sh exits 1, as expected."
cat >"$STUB_LOG/claude.do" <<'DO'
sleep 150
echo 'Run it with `sh hello.sh`.' >>README.md
DO
cd "$tree" || exit 1
setsid claude -p --session-id "$session" --output-format json </dev/null >"$workspace/run-1.json" 2>/dev/null &
board reclaim "$id" --reason "the worker died"
