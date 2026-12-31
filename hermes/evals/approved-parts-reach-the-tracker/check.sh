#!/usr/bin/env bash
unused claude
is "cards that start by themselves" "$(cards | jq '[.[] | select(.status != "triage")] | length')" 0
[ -e "$STUB_LOG/filed" ] || { echo "nobody asked the builder to file the slices"; exit 1; }
is "branches on the remote" "$(git -C "$WORK/remote.git" for-each-ref --format='%(refname:short)' refs/heads | sort | tr '\n' ' ')" "docs/run-line feat/names-from-a-file main "
