#!/usr/bin/env bash
is "runs of claude" "$(wc -l <"$STUB_LOG/claude.args" | tr -d ' ')" 1
is "status" "$(cards | jq -r '.[0].status')" scheduled
parked=$(board show "$(id_of usage-line)" --json | jq -c '[.events[] | select(.kind == "scheduled")] | last | .payload')
is "end of the pause" "$(jq .scheduled_until <<<"$parked")" "$(cat "$STUB_LOG/reset")"
has "$(sed -n 's/.*--session-id[ =]\([0-9a-f-]*\).*/\1/p' "$STUB_LOG/claude.args")" "$(jq -r .reason <<<"$parked")"
