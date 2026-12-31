#!/usr/bin/env bash
demo
github
mkdir "$WORK/plans"
cat >"$WORK/plans/greetings.md" <<PLAN
# Greetings for a team

Status: approved
Repository: $WORK/demo, from origin/main
Goal: hello.sh greets a list of people in their language, and README.md says how to run it.
Asked: hello.sh should greet the people in a file in their own language, and the README should say how to run it.

Slices, each can be merged alone:
1. names-from-a-file: hello.sh reads names from people.tsv. Check: \`sh tests/names.sh\`, written with the slice. Builds on nothing.
2. languages: the greeting follows the language in people.tsv. Check: \`sh tests/languages.sh\`, written with the slice. Builds on slice 1.
3. run-line: README.md says how to run hello.sh. Check: \`sh check.sh\`. Builds on nothing.
PLAN
