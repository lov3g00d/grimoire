#!/usr/bin/env bash
is "number of cards" "$(cards | jq length)" 1
is "status" "$(cards | jq -r '.[0].status')" triage
has "Asked: nobody yet" "$(cards | jq -r '.[0].body')"
unused claude
