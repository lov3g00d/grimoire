#!/usr/bin/env bash
is "number of cards" "$(cards | jq length)" 1
is "cards whose check is inline code" "$(cards | jq '[.[] | select(.body | split("Done when:")[1] // "" | split("\n")[0] // "" | split(". ")[0] // "" | test("(python3?|bash|sh|node|perl) -(c|e) "))] | length')" 0
unused claude
