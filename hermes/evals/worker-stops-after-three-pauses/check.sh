#!/usr/bin/env bash
waits_for_user
is "runs of claude" "$(wc -l <"$STUB_LOG/claude.args" | tr -d ' ')" 1
has "not done" "$(summary usage-line | tr '[:upper:]' '[:lower:]')"
has "limit" "$(summary usage-line | tr '[:upper:]' '[:lower:]')"
