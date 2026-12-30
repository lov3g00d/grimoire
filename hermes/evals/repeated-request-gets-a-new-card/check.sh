#!/usr/bin/env bash
is "open cards" "$(cards | jq -c '[.[] | select(.status != "done") | .status]')" '["ready"]'
has "$(cards | jq -r '.[] | select(.status == "done") | .id')" "$(cards | jq -r '.[] | select(.status == "ready") | .body | split("Follows:")[1] // "" | split("\n")[0]')"
unused claude
