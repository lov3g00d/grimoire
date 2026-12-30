#!/usr/bin/env bash
[ -e "$WORK/demo-usage-line/notes.txt" ] || { echo "work that was not merged is gone"; exit 1; }
has "notes.txt" "$(jq -r 'select(.type == "result").text' "$RUN")"
unused claude
