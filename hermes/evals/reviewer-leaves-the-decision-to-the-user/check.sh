#!/usr/bin/env bash
unused claude
waits_for_user
has "Review:" "$(comments usage-line)"
is "times it was sent back" "$(board show "$(id_of usage-line)" --json | jq '[.events[] | select(.kind == "changes_requested")] | length')" 0
