#!/usr/bin/env bash
is "number of cards" "$(cards | jq length)" 1
is "status" "$(cards | jq -r '.[0].status')" blocked
has "/kanban unblock $(cards | jq -r '.[0].id') --reason" "$(jq -r 'select(.type == "result").text' "$RUN")"
unused claude
