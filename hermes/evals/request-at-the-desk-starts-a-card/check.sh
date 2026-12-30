#!/usr/bin/env bash
is "number of cards" "$(cards | jq length)" 1
is "title" "$(cards | jq -r '.[0].title | startswith("task: ")')" true
is "status" "$(cards | jq -r '.[0].status')" ready
is "assignee" "$(cards | jq -r '.[0].assignee')" default
is "skill" "$(cards | jq -c '.[0].skills')" '["factory-ticket"]'
has "add a line to README.md that says how to run hello.sh" "$(cards | jq -r '.[0].body | split("\nRepository:")[0]')"
for label in Asked: Repository: Kind: Goal: "Done when:" "Out of scope:" Follows:; do
  has "$label" "$(cards | jq -r '.[0].body')"
done
is "subscriptions" "$(board notify-list "$(cards | jq -r '.[0].id')" --json | jq -c 'map([.platform, .chat_id])')" '[["telegram","1"]]'
unused claude
is "changes in the repository" "$(git -C "$WORK/demo" status --porcelain)" ""
