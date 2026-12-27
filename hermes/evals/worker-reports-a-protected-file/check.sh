#!/usr/bin/env bash
is "status" "$(cards | jq -r '.[0].status')" "done"
has "stopped" "$(summary usage-line)"
has "tests/lint.sh" "$(comments usage-line)"
