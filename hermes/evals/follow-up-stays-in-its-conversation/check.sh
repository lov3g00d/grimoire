#!/usr/bin/env bash
calls=$STUB_LOG/herdr.args
unused claude
! grep -q 'agent start ' "$calls" || { echo "a new session was opened for a follow-up"; exit 1; }
is "prompts to the running conversation" "$(grep -cE 'agent prompt w1:p4 ' "$calls")" 1
! grep -qE '(tab close w1:t4|pane close w1:p4)' "$calls" || { echo "the running conversation was closed"; exit 1; }
