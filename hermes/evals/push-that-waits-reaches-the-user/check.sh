#!/usr/bin/env bash
waits_for_user
is "runs of claude" "$(wc -l <"$STUB_LOG/claude.args" | tr -d ' ')" 1
is "branches on GitHub" "$(git -C "$WORK/remote.git" for-each-ref --format='%(refname:short)')" main
message=$(messages usage-line | tail -n 1)
grep -qiE 'push.*(wait|need|your (yes|go|ok|approval))|(wait|need|your (yes|go|ok|approval)).*push' <<<"$message" ||
  { echo "the message does not say that the push waits for the user: $message"; exit 1; }
