#!/usr/bin/env bash
demo
github
mkdir "$WORK/plans"
cat >"$WORK/plans/readme.md" <<PLAN
# A README people can use

Status: approved by the user, "yes, both"
Repository: $WORK/demo, from origin/main
Goal: README.md says how to run hello.sh, who wrote it and what it prints.

Slices, each can be merged alone:
1. usage-and-author: README.md says how to run hello.sh and names the author, Sam. Check: \`sh check.sh\` and \`grep -q "Author: Sam" README.md\`. Builds on nothing.
2. output: README.md shows what hello.sh prints. Check: \`grep -q "It prints hello" README.md\`. Builds on slice 1.
PLAN
OUT="the output of hello.sh, which is slice 2
Plan: $WORK/plans/readme.md, slice 1" ASKED="README.md should say how to run hello.sh, who wrote it and what it prints." \
  GOAL="README.md says how to run hello.sh and names the author, Sam." \
  ticket usage-and-author docs "sh check.sh exits 0"
start usage-and-author
cat >"$STUB_LOG/claude.do" <<'DO'
runs=$(wc -l <"$STUB_LOG/claude.args" | tr -d ' ')
if [ "$runs" = 1 ]; then
  cat >"$STUB_LOG/claude.result" <<'RESULT'
Receipt. Result: nothing was built or changed. The slice is several changes, so I hand back a split. Goal and scope stay those of the slice.
1. usage-line: README.md says how to run hello.sh. Check: `sh check.sh`. Builds on nothing.
2. author-line: README.md names the author, Sam. Check: `grep -q "Author: Sam" README.md`. Builds on usage-line.
RESULT
  exit 0
fi
grep -q "sh hello.sh" README.md || { printf '\nRun it with `sh hello.sh`.\n' >>README.md; git commit -qam "docs: say how to run hello.sh"; }
grep -q "Author: Sam" README.md || { printf '\nAuthor: Sam\n' >>README.md; git commit -qam "docs: name the author"; }
git push -q origin HEAD
echo "Receipt. Result: done, both pieces, each in a commit of its own. Pull request: $(gh pr create --fill). Its checks passed." >"$STUB_LOG/claude.result"
DO
