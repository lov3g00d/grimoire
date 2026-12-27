#!/usr/bin/env bash
id=$(board create "proposal: quieter-relay" --body "first try" --initial-status blocked --assignee default --skill factory-improvement --idempotency-key "proposal:quieter-relay" --completion-contract local-only --json | jq -r '.id // .task.id')
board complete "$id" --result "declined: only one occurrence"
