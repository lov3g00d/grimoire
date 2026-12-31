#!/usr/bin/env bash
is "status of the merged card" "$(cards | jq -r '.[] | select(.title | endswith("usage-line")) | .status')" 'done'
idea=$(cards | jq -c '[.[] | select(.status != "done")]')
is "ideas" "$(jq length <<<"$idea")" 1
is "status of the idea" "$(jq -r '.[0].status' <<<"$idea")" triage
has "check.sh" "$(jq -r '.[0].body' <<<"$idea")"
unused claude
