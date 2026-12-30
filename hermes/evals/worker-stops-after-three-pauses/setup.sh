#!/usr/bin/env bash
. "${BASH_SOURCE[0]%/*}/../worker-parks-at-a-usage-limit/setup.sh"
id=$(id_of usage-line)
session=11111111-2222-4333-8444-555555555555
git -C "$WORK/demo" worktree add -q -b docs/usage-line "$WORK/demo-usage-line"
board comment "$id" "Session $session, start $(git -C "$WORK/demo" rev-parse main), worktree $WORK/demo-usage-line. Before: sh check.sh exits 1, as expected."
for _ in 1 2 3; do
  board claim "$id"
  board schedule "$id" "usage limit, session $session" --until 2000-01-01T00:00:00Z
  board dispatch --dry-run
done
