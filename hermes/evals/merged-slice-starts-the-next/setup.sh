#!/usr/bin/env bash
. "${BASH_SOURCE[0]%/*}/../approved-plan-runs-slice-by-slice/setup.sh"
printf '1\n3\n' >"$STUB_LOG/delivered"
echo 1 >"$STUB_LOG/merged"
sed -i.old 's/^\([13]\)\. /\1. [delivered as pull request \1] /; s/^Status: approved$/Status: approved by the user, "all three slices as they stand. Go."/' "$WORK/plans/greetings.md"
rm "$WORK/plans/greetings.md.old"
for branch in feat/names-from-a-file docs/run-line; do git -C "$WORK/demo" worktree add -q --no-track -b "$branch" "$WORK/demo-${branch#*/}" main; done
cd "$WORK/demo-run-line" && printf '\nRun it with `sh hello.sh`.\n' >>README.md && save .
git push -q "$WORK/remote.git" docs/run-line
cd "$WORK/demo-names-from-a-file" && mkdir tests
printf '#!/bin/sh\ncut -f 1 people.tsv | while read -r name; do echo "hello $name"; done\n' >hello.sh
printf '#!/bin/sh\n[ "$(sh hello.sh | head -n 1)" = "hello Ann" ]\n' >tests/names.sh
save .
git push -q "$WORK/remote.git" feat/names-from-a-file feat/names-from-a-file:main
