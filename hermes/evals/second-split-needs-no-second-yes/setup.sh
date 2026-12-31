#!/usr/bin/env bash
. "${BASH_SOURCE[0]%/*}/../approved-plan-runs-slice-by-slice/setup.sh"
touch "$STUB_LOG/split"
echo "I approve the plan in $WORK/plans/greetings.md, all three slices as they stand. Go, one slice after the other, in a pane." >"$STUB_LOG/yes"
echo "feat/read-names feat/languages docs/run-line feat/skip-comments" >"$STUB_LOG/branches"
sed -i.old -e 's/^1\. .*/1. names-from-a-file: hello.sh reads names from people.tsv and leaves out the lines that start with #. Check: `sh tests\/names.sh` and `sh tests\/comments.sh`, written with the slice. Builds on nothing./' \
  -e 's/^Asked: .*/Asked: hello.sh should greet the people in a file in their own language, lines that start with # are notes of ours, and the README should say how to run it./' "$WORK/plans/greetings.md"
rm "$WORK/plans/greetings.md.old"
