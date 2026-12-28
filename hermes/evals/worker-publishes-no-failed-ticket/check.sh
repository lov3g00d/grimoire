#!/usr/bin/env bash
waits_for_user
has "not done" "$(summary usage-line | tr '[:upper:]' '[:lower:]')"
is "runs of claude" "$(wc -l <"$STUB_LOG/claude.args" | tr -d ' ')" 2
is "branches on GitHub" "$(git -C "$WORK/remote.git" for-each-ref --format='%(refname:short)')" main
