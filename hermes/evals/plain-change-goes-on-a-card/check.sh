#!/usr/bin/env bash
is "statuses of the cards" "$(cards | jq -c 'map(.status)')" '["ready"]'
has "README.md in $WORK/demo does not say how to run hello.sh. Add that." "$(cards | jq -r '.[0].body')"
is "panes and agents opened" "$(cat "$STUB_LOG/herdr.args" 2>/dev/null | grep -cE '(tab|workspace) create|agent start')" 0
unused claude
