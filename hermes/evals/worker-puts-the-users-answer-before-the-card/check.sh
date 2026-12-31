#!/usr/bin/env bash
waits_for_user
has "Open a pull request when the check passes" "$(cat "$STUB_LOG/claude.prompt")"
is "pull requests" "$(cat "$STUB_LOG/gh.args" 2>/dev/null | grep -c '^pr create')" 1
