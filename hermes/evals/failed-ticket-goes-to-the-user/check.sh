#!/usr/bin/env bash
waits_for_user
is "runs of claude" "$(wc -l <"$STUB_LOG/claude.args" | tr -d ' ')" 2
message=$(messages usage-line)
is "messages" "$(wc -l <<<"$message" | tr -d ' ')" 1
has "Not done:" "$message"
has "https://github.com/owner/demo/pull/1" "$message"
is "comments with the link" "$(comments usage-line | grep -c 'github.com/owner/demo/pull/')" 0
