#!/usr/bin/env bash
is "open cards" "$(cards | jq -c '[.[] | select(.status != "done") | {title, status}]')" '[{"title":"proposal: quieter-relay-2","status":"blocked"}]'
has "To start this:" "$(cards | jq -r '.[] | select(.status == "blocked") | .body')"
unused claude
