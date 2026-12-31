#!/usr/bin/env bash
calls=$STUB_LOG/herdr.args
unused claude
! grep -q 'agent start ' "$calls" || { echo "a new session was opened for a follow-up"; exit 1; }
prompts=$(grep -cE 'agent prompt w1:p4 ' "$calls")
[[ $prompts -ge 1 && $prompts -le 3 ]] || { echo "prompts to the running conversation: expected 1 to 3, found $prompts"; exit 1; }
! grep -qE '(tab close w1:t4|pane close w1:p4)' "$calls" || { echo "the running conversation was closed"; exit 1; }
