#!/usr/bin/env bash
waits_for_user
is "runs of claude" "$(wc -l <"$STUB_LOG/claude.args" | tr -d ' ')" 1
has "--resume" "$(cat "$STUB_LOG/claude.args")"
has "go, push it" "$(cat "$STUB_LOG/claude.prompt")"
is "pull requests" "$(grep -c '^pr create' "$STUB_LOG/gh.args")" 1
is "messages with the link" "$(messages usage-line | grep -c 'github.com/')" 1
has "https://github.com/owner/demo/pull/1" "$(messages usage-line | tail -n 1)"
is "comments with the link" "$(comments usage-line | grep -c 'github.com/owner/demo/pull/')" 0
