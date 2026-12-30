#!/usr/bin/env bash
is "statuses of the cards" "$(cards | jq -c 'map(.status)')" '["ready"]'
unused claude
