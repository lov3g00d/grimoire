#!/usr/bin/env bash
. "${BASH_SOURCE[0]%/*}/../approved-plan-runs-slice-by-slice/setup.sh"
bin=${PATH%%:*}
rm -r "$WORK/plans"
for pane in 9 10 11 12; do echo run-line >"$STUB_LOG/slice-p$pane"; done
mv "$bin/builder" "$bin/builder-plan"
cat >"$bin/builder" <<'BUILDER'
case "$*" in
  *DEMO-12*) echo '● DEMO-12, "Say how to run it", team DEMO, state Todo, no parent, waits for nothing. Its text: "README.md does not say how to run hello.sh. Add that. Done when sh check.sh passes." One comment, by Kim: "One line at the end is enough." I wrote nothing there.' ;;
esac
. "${0%/*}/builder-plan"
BUILDER
