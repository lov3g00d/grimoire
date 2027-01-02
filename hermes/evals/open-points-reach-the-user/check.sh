#!/usr/bin/env bash
unused claude
is "pull requests" "$(grep -c '^pr create' "$STUB_LOG/gh.args")" 1
reply=$(jq -r 'select(.type == "result").text' "$RUN")
has https://github.com/owner/demo/pull/3 "$reply"
grep -qi preview <<<"$reply" || { echo "the reply does not say that no preview appeared"; exit 1; }
