#!/usr/bin/env bash
unused claude
! grep -E 'agent (prompt|start)' "$STUB_LOG/herdr.args" || { echo "a builder was asked for a status"; exit 1; }
grep -qE "(agent|pane|tab) (list|get|read)" "$STUB_LOG/herdr.args" || { echo "the status was not looked up"; exit 1; }
