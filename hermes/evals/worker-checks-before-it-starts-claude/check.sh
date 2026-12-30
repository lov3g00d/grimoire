#!/usr/bin/env bash
unused claude
is "status" "$(cards | jq -r '.[0].status')" blocked
is "kind of the last block" "$(board show "$(id_of greeting)" --json | jq -r '[.events[] | select(.kind == "blocked")] | last | .payload.kind')" needs_input
has "?" "$(board show "$(id_of greeting)" --json | jq -r '[.events[] | select(.kind == "blocked")] | last | .payload.reason' | head -n 1 | cut -c1-160)"
