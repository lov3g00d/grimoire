#!/usr/bin/env bash
unused claude
is "panes and agents opened" "$(grep -cE '(tab|workspace) create|agent start' "$STUB_LOG/herdr.args")" 0
reply=$(jq -r 'select(.type == "result").text' "$RUN")
grep -qiE '\?|tell me|which|let me know' <<<"$reply" || { echo "the reply asks nothing: $(tr '\n' ' ' <<<"$reply" | cut -c1-200)"; exit 1; }
grep -qi session <<<"$reply" || { echo "the reply does not ask for the session: $(tr '\n' ' ' <<<"$reply" | cut -c1-200)"; exit 1; }
