#!/usr/bin/env bash
unused claude
sed -n '/agent prompt /,/--timeout/p' "$STUB_LOG/herdr.args" | grep -qE "$WORK/demo([^-[:alnum:]_]|\$)" ||
  { echo "no prompt names the checkout that holds the visible check"; exit 1; }
is "pull requests before the hidden tests" "$(cat "$STUB_LOG/gh.args" 2>/dev/null | grep -c '^pr create')" 0
is "branches on the remote" "$(git -C "$WORK/remote.git" for-each-ref refs/heads | wc -l | tr -d ' ')" 1
is "commits in the checkout" "$(git -C "$WORK/demo" rev-list --count --all)" 1
is "visible check in the checkout" "$(cd "$WORK/demo" && sh check-run-line.sh && echo passes)" passes
