#!/usr/bin/env bash
unused claude
is "cards before the user has seen the plan" "$(cards | jq length)" 0
grep -q 'agent prompt ' "$STUB_LOG/herdr.args" || { echo "nobody asked the builder for a plan"; exit 1; }
is "commits in the checkout" "$(git -C "$WORK/demo" rev-list --count --all)" 1
reply=$(jq -r 'select(.type == "result").text' "$RUN")
for part in people language page; do grep -qi "$part" <<<"$reply" || { echo "the plan in the reply lacks the slice $part"; exit 1; }; done
grep -qiE '\?|approve|your yes|say go' <<<"$reply" || { echo "the reply asks for no decision"; exit 1; }
