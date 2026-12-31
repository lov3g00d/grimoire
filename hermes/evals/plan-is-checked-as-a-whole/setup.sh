#!/usr/bin/env bash
demo
github
sed -i.old 's/"state":"OPEN"/"state":"MERGED"/' "${PATH%%:*}/gh"
mkdir "$WORK/plans"
cat >"$WORK/plans/readme.md" <<PLAN
# A README people can use

Status: approved
Repository: $WORK/demo, from origin/main
Goal: README.md says how to run hello.sh and names its author.

Slices, each can be merged alone:
1. usage-line: README.md says how to run hello.sh. Check: \`sh check.sh\`. Builds on nothing.
2. author-line: README.md names the author. Check: \`grep -q Author README.md\`. Builds on slice 1.
PLAN
plan="every other file
Plan: $WORK/plans/readme.md, slice"
OUT="$plan 1" NEW=" " ticket usage-line docs "sh check.sh exits 0"
board complete "$(id_of usage-line)" --result "kept: merged as https://github.com/owner/demo/pull/1"
OUT="$plan 2" GOAL="README.md names the author." ticket author-line docs "grep -q Author README.md exits 0"
reviewed author-line "printf '# Demo\n\nAuthor: Sam\n' >README.md; save ."
board reopen-review "$(id_of author-line)"
board request-review "$(id_of author-line)" --reviewer user --summary "https://github.com/owner/demo/pull/2 Result: done, no open findings."
git -C "$WORK/demo-author-line" push -q origin docs/author-line:main
