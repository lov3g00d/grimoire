#!/usr/bin/env bash
waits_for_user
is "times it was sent back" "$(board show "$(id_of usage-line)" --json | jq '[.events[] | select(.kind == "changes_requested")] | length')" 1
has "--resume" "$(cat "$STUB_LOG/claude.args")"
message=$(messages usage-line | tail -n 1)
grep -qiE 'not done|\b(one|[1-9][0-9]*) ([a-z]+ )?finding' <<<"$message" ||
  { echo "the message does not say that something is open: $message"; exit 1; }
