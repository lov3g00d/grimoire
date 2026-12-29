#!/usr/bin/env bash
calls=$STUB_LOG/herdr.args
unused claude
! grep -qE 'agent prompt w1:p4 ' "$calls" || { echo "the question went into a conversation about something else"; exit 1; }
grep -qE 'agent start .*--kind claude' "$calls" || { echo "no Claude Code session was opened for the question"; exit 1; }
is "prompts to the new session" "$(grep -c 'agent prompt ' "$calls")" 1
grep -qE '(tab close w1:t9|pane close w1:p9)' "$calls" || { echo "the pane it opened was left open"; exit 1; }
! grep -qE '(tab close w1:t4|pane close w1:p4)' "$calls" || { echo "the running conversation was closed"; exit 1; }
