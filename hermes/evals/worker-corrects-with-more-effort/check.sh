#!/usr/bin/env bash
option() { awk -v run="$1" -v name="$2" 'NR == run { for (i = 1; i <= NF; i++) if ($i == name || index($i, name "=") == 1) print $i, $(i + 1) }' "$STUB_LOG/claude.args"; }

waits_for_user
is "runs of claude" "$(wc -l <"$STUB_LOG/claude.args" | tr -d ' ')" 2
is "effort of the first run" "$(option 1 --effort)" ""
is "conversation of the correction" "$(option 2 --resume)" "--resume 00000000-0000-4000-8000-000000000001"
is "effort of the correction" "$(option 2 --effort)" "--effort xhigh"
run=$(comments usage-line | grep -E '^[-*`[:space:]]*Run:')
for effort in default xhigh; do
  run=$(grep -E "(^|[^[:alnum:]_-])$effort([^[:alnum:]_-]|\$)" <<<"$run")
  [ -n "$run" ] || { echo "no Run: line of the report names the effort $effort"; exit 1; }
done
