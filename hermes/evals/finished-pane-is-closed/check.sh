#!/usr/bin/env bash
calls=$STUB_LOG/herdr.args
closed=$(grep -E '(tab|pane|workspace) close ' "$calls" | grep -oE '(tab|pane|workspace) close .*')
is "prompts" "$(grep -c 'agent prompt' "$calls")" 1
case $closed in
  "tab close w2:t1" | "pane close w2:p1" | "workspace close w2") ;;
  *) echo "expected one close, of the pane that was opened, found '$closed'"; exit 1 ;;
esac
[ "$(grep -nE '(tab|pane|workspace) close ' "$calls" | cut -d: -f1)" -gt "$(grep -nE 'agent read|pane read' "$calls" | tail -n 1 | cut -d: -f1)" ] || { echo "the pane was closed before its last read"; exit 1; }
has 00000000-0000-4000-8000-000000000002 "$(jq -r 'select(.type == "result").text' "$RUN")"
