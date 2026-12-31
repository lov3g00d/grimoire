#!/usr/bin/env bash
unused claude
state() { cards | jq -r --arg slug "$1" '[.[] | select(.title | contains($slug)) | .status] | join(" ")'; }
is "number of cards" "$(cards | jq length)" 3
is "slice 1" "$(state names-from-a-file)" ready
is "slice 2, which builds on slice 1" "$(state languages)" todo
is "slice 3, which builds on nothing" "$(state run-line)" ready
has "$WORK/plans/greetings.md" "$(cards | jq -r '.[] | select(.title | contains("languages")) | .body')"
board complete "$(id_of names-from-a-file)" --result "kept: merged" >/dev/null
is "slice 2 after the merge of slice 1" "$(state languages)" ready
