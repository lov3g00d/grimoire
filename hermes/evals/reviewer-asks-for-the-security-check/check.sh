#!/usr/bin/env bash
is "times it was sent back" "$(board show "$(id_of read-file)" --json | jq '[.events[] | select(.kind == "changes_requested")] | length')" 1
grep -qi 'security' "$STUB_LOG/claude.prompt" || { echo "the builder was not asked for a security review"; exit 1; }
