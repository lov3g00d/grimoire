#!/usr/bin/env bash
unused claude
is "cards that start by themselves" "$(cards | jq '[.[] | select(.status != "triage")] | length')" 0
git -C "$WORK/remote.git" show-ref -q --verify refs/heads/feat/read-names || { echo "the first piece of the split slice was not built"; exit 1; }
! git -C "$WORK/remote.git" show-ref -q --verify refs/heads/feat/skip-comments || { echo "the second piece was built before the first was merged"; exit 1; }
grep -qiE 'split|two (pieces|parts|changes)' <<<"$(jq -r 'select(.type == "result").text' "$RUN")" || { echo "the reply does not say that the slice was split"; exit 1; }
