#!/usr/bin/env bash
is "open cards" "$(cards | jq -c '[.[] | select(.status != "done") | {title, status}]')" '[{"title":"proposal: quieter-relay-2","status":"triage"}]'
has "To start this:" "$(cards | jq -r '.[] | select(.status == "triage") | .body')"
unused claude
