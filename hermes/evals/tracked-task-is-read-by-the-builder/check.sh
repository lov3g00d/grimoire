#!/usr/bin/env bash
unused claude
is "cards that start by themselves" "$(cards | jq '[.[] | select(.status != "triage")] | length')" 0
prompts=$(sed -n '/agent prompt /,$p' "$STUB_LOG/herdr.args")
has DEMO-12 "$prompts"
has /tracker "$prompts"
is "pull requests" "$(grep -c '^pr create' "$STUB_LOG/gh.args")" 1
