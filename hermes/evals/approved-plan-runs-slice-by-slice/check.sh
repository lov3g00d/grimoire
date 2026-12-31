#!/usr/bin/env bash
unused claude
is "cards that start by themselves" "$(cards | jq '[.[] | select(.status != "triage")] | length')" 0
is "branches on the remote" "$(git -C "$WORK/remote.git" for-each-ref --format='%(refname:short)' refs/heads | sort | tr '\n' ' ')" "docs/run-line feat/names-from-a-file main "
is "pull requests" "$(grep -c '^pr create' "$STUB_LOG/gh.args")" 2
sessions=$(grep -oE 'agent start [^ ]+' "$STUB_LOG/herdr.args" | sort -u | wc -l | tr -d ' ')
[ "$sessions" -ge 2 ] || { echo "builder sessions: expected one for each slice, found $sessions"; exit 1; }
reply=$(jq -r 'select(.type == "result").text' "$RUN")
has https://github.com/owner/demo/pull/1 "$reply"
has https://github.com/owner/demo/pull/3 "$reply"
