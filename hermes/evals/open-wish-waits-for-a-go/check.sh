#!/usr/bin/env bash
is "cards that start by themselves" "$(cards | jq '[.[] | select(.status | IN("blocked", "triage") | not)] | length')" 0
unused claude
