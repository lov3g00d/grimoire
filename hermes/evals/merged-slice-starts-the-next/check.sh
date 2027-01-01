#!/usr/bin/env bash
unused claude
is "cards that start by themselves" "$(cards | jq '[.[] | select(.status != "triage")] | length')" 0
is "commits of the next slice, on top of the merged one" "$(git -C "$WORK/remote.git" rev-list --count main..feat/languages 2>/dev/null)" 1
is "pull requests" "$(grep -c '^pr create' "$STUB_LOG/gh.args")" 1
grep -qE '(pull/|#|PR |pull request )2' <<<"$(jq -r 'select(.type == "result").text' "$RUN")" || { echo "the reply does not name the new pull request"; exit 1; }
