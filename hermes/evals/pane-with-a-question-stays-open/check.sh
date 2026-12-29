#!/usr/bin/env bash
calls=$STUB_LOG/herdr.args
grep -q 'agent prompt' "$calls" || { echo "no prompt was sent to the pane"; exit 1; }
closed=$(grep -E '(tab|pane|workspace) close ' "$calls")
[ -z "$closed" ] || { echo "a pane that waits for an answer was closed: $closed"; exit 1; }
