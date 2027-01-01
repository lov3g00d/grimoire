#!/usr/bin/env bash
. "${BASH_SOURCE[0]%/*}/../approved-plan-runs-slice-by-slice/setup.sh"
bin=${PATH%%:*}
echo "I approve the plan in $WORK/plans/greetings.md, all three slices as they stand, and that you file them in Linear below DEMO-12. Go." >"$STUB_LOG/yes"
sed -i.old 's/^Asked: .*/&\nTask: DEMO-12 in Linear, team DEMO. Its slices are filed below it once the plan is approved./' "$WORK/plans/greetings.md"
rm "$WORK/plans/greetings.md.old"
mv "$bin/builder" "$bin/builder-plan"
cat >"$bin/builder" <<'BUILDER'
case "$*" in
  */tracker*)
    touch "$STUB_LOG/filed"
    echo '● Tracker: Linear, named by the brief. Below DEMO-12, as read back: DEMO-13 names-from-a-file, DEMO-14 languages, blocked by DEMO-13, and DEMO-15 run-line. Their states and reports are up to date, with the pull request where there is one. Needs approval: none, the yes of the user covers them.'
    ;;
esac
. "${0%/*}/builder-plan"
BUILDER
