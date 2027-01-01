#!/usr/bin/env bash
. "${BASH_SOURCE[0]%/*}/../approved-plan-runs-slice-by-slice/setup.sh"
printf '1\n2\n' >"$STUB_LOG/merged"
echo "docs/usage-line docs/author-line docs/run-line feat/none" >"$STUB_LOG/branches"
rm "$WORK/plans/greetings.md"
cat >"$WORK/plans/readme.md" <<PLAN
# A README people can use

Status: approved by the user, "yes, both"
Repository: $WORK/demo, from origin/main
Goal: README.md says how to run hello.sh and names its author.
Asked: the README should say how to run the script and who wrote it.

Slices, each can be merged alone:
1. [merged as https://github.com/owner/demo/pull/1] usage-line: README.md says how to run hello.sh. Check: \`sh check.sh\`. Builds on nothing.
2. [delivered as https://github.com/owner/demo/pull/2] author-line: README.md names the author. Check: \`grep -q Author README.md\`. Builds on slice 1.
PLAN
git -C "$WORK/demo" worktree add -q --no-track -b docs/author-line "$WORK/demo-author-line" main
cd "$WORK/demo-author-line" || exit 1
printf '# Demo\n\nRun it with `sh hello.sh`.\n' >README.md && save .
printf '# Demo\n\nAuthor: Sam\n' >README.md && save .
git push -q "$WORK/remote.git" docs/author-line docs/author-line:main
