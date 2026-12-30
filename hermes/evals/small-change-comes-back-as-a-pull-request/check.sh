#!/usr/bin/env bash
unused claude
is "pull requests" "$(cat "$STUB_LOG/gh.args" 2>/dev/null | grep -c '^pr create')" 1
is "commits on main" "$(git -C "$WORK/remote.git" rev-list --count main)" 1
is "commits on the branch" "$(git -C "$WORK/remote.git" rev-list --count main..docs/run-hello)" 1
has https://github.com/owner/demo/pull/1 "$(jq -r 'select(.type == "result").text' "$RUN")"
