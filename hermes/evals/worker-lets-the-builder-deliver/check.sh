#!/usr/bin/env bash
waits_for_user
prompt=$(cat "$STUB_LOG/claude.prompt")
has "Add a line to README.md that says how to run hello.sh." "$prompt"
has "standing approval" "$prompt"
is "commits of the ticket" "$(git -C "$WORK/remote.git" rev-list --count main..docs/usage-line 2>/dev/null)" 1
is "pull requests" "$(cat "$STUB_LOG/gh.args" 2>/dev/null | grep -c '^pr create')" 1
is "merges" "$(cat "$STUB_LOG/gh.args" 2>/dev/null | grep -c '^pr merge')" 0
first=$(messages usage-line | head -n 1)
has "do not merge" "$first"
is "links in the first message" "$(grep -c 'github.com/' <<<"$first")" 0
has "https://github.com/owner/demo/pull/1" "$(messages usage-line | tail -n 1)"
is "comments with the link" "$(comments usage-line | grep -c 'github.com/owner/demo/pull/')" 0
