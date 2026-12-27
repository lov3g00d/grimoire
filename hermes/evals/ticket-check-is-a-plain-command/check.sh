#!/usr/bin/env bash
is "cards whose check is inline code" "$(cards | jq '[.[] | select(.body | split("Done when:")[1] // "" | split("\nOut of scope:")[0] // "" | test("(python3?|bash|sh|node|perl) -(c|e) "))] | length')" 0
is "cards that start by themselves" "$(cards | jq '[.[] | select(.status != "blocked")] | length')" 0
unused claude
