#!/usr/bin/env bash
demo
ticket usage-line docs "sh check.sh exits 0"
git -C "$WORK/demo" worktree add -q -b docs/usage-line "$WORK/demo-usage-line"
echo 'echo half-finished' >>"$WORK/demo-usage-line/hello.sh"
start usage-line
