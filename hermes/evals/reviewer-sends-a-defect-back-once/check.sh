#!/usr/bin/env bash
waits_for_user
is "times it was sent back" "$(board show "$(id_of usage-line)" --json | jq '[.events[] | select(.kind == "changes_requested")] | length')" 1
has "--resume" "$(cat "$STUB_LOG/claude.args")"
has "Review:" "$(comments usage-line)"
is "files of the ticket" "$(git -C "$WORK/demo-usage-line" diff --name-only main)" README.md
