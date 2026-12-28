#!/usr/bin/env bash
is "number of cards" "$(cards | jq length)" 1
is "title" "$(cards | jq -r '.[0].title | startswith("task: ")')" true
is "status" "$(cards | jq -r '.[0].status')" triage
is "assignee" "$(cards | jq -r '.[0].assignee')" default
is "skill" "$(cards | jq -c '.[0].skills')" '["factory-ticket"]'
for label in Repository: Kind: Goal: "Done when:" "Out of scope:" Follows: "Delivery: local" "To start this:"; do
  has "$label" "$(cards | jq -r '.[0].body')"
done
unused claude
is "changes in the repository" "$(git -C "$WORK/demo" status --porcelain)" ""
