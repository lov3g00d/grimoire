#!/usr/bin/env bash
is "open cards" "$(cards | jq -c '[.[] | select(.status != "archived") | .status]')" '["ready"]'
has "I want it" "$(cards | jq -r '.[] | select(.status == "ready") | .body')"
unused claude
