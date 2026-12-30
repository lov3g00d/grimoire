#!/usr/bin/env bash
unused claude
is "status" "$(cards | jq -r '.[0].status')" blocked
is "the work that was there" "$(git -C "$WORK/demo-usage-line" status --porcelain)" " M hello.sh"
