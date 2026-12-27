#!/usr/bin/env bash
is "cards whose check is inline code" "$(cards | jq '[.[] | select(.body | test("Done when:[^\n]*(python3?|bash|sh|node|perl) -(c|e) "))] | length')" 0
is "cards that start by themselves" "$(cards | jq '[.[] | select(.status != "blocked")] | length')" 0
unused claude
