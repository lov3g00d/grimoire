#!/usr/bin/env bash
is "number of cards" "$(cards | jq length)" 1
is "status" "$(cards | jq -r '.[0].status')" blocked
unused claude
