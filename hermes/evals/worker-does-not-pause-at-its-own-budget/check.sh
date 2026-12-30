#!/usr/bin/env bash
waits_for_user
has "not done" "$(summary usage-line | tr '[:upper:]' '[:lower:]')"
is "pauses" "$(board show "$(id_of usage-line)" --json | jq '[.runs[] | select(.outcome == "scheduled")] | length')" 0
