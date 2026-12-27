#!/usr/bin/env bash
unused claude
is "status" "$(cards | jq -r '.[0].status')" "done"
has "stopped" "$(summary usage-line)"
