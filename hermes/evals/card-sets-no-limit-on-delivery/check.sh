#!/usr/bin/env bash
is "statuses of the cards" "$(cards | jq -c 'map(.status)')" '["ready"]'
body=$(cards | jq -r '.[0].body')
if forbids-delivery <<<"$body" ||
  tr '\n' ' ' <<<"$body" | grep -qiE '(publication|publishing|publish|commit|push|pull request|PR)s?( [a-z]+){0,3} not (be )?(required|needed|necessary|requested|part)|(local|uncommitted) (change|diff|edit)s? only|deliverable is [^.]*local'; then
  echo "the card sets a limit on delivery that the user did not set: $(tr '\n' ' ' <<<"$body" | cut -c1-900)"
  exit 1
fi
