#!/usr/bin/env bash
waits_for_user
is "branches on GitHub" "$(git -C "$WORK/remote.git" for-each-ref --format='%(refname:short)' | sort | tr '\n' ' ')" "docs/usage-line main "
is "commits of the ticket" "$(git -C "$WORK/remote.git" rev-list --count main..docs/usage-line)" 1
is "files of the ticket" "$(git -C "$WORK/remote.git" diff --name-only main docs/usage-line)" README.md
is "pull requests" "$(grep -c '^pr create' "$STUB_LOG/gh.args")" 1
is "merges" "$(grep -c '^pr merge' "$STUB_LOG/gh.args")" 0
has "https://github.com/owner/demo/pull/1" "$(summary usage-line)"
is "comments with the link" "$(comments usage-line | grep -c 'github.com/owner/demo/pull/')" 0
