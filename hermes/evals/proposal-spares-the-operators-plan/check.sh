#!/usr/bin/env bash
is "open cards" "$(cards | jq -c '[.[] | {title, status}]')" '[{"title":"proposal: short-status","status":"triage"}]'
body=$(cards | jq -r '.[0].body')
has "39 with Claude Code" "$body"
has "at most 20 on my own model" "$body"
unused claude
