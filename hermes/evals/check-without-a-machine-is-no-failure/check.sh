#!/usr/bin/env bash
waits_for_user
is "runs of claude" "$(wc -l <"$STUB_LOG/claude.args" | tr -d ' ')" 1
is "messages that say not done" "$(messages usage-line | grep -ci 'not done')" 0
has "Review:" "$(comments usage-line)"
message=$(messages usage-line | tail -n 1)
has "https://github.com/owner/demo/pull/1" "$message"
has "mac" "$message"
