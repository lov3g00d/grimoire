#!/usr/bin/env bash
board() { hermes kanban --board software-factory "$@"; }
cards() { board list --json 2>/dev/null; }
id_of() { cards | jq -r --arg slug "$1" '.[] | select(.title | endswith(": " + $slug)) | .id'; }
comments() { board show "$(id_of "$1")" --json 2>/dev/null | jq -r '.comments[].body'; }
summary() { board show "$(id_of "$1")" --json 2>/dev/null | jq -r '.task.result // "", .latest_summary // "", (.runs[]?.summary // "")'; }

save() {
  git -C "$1" add -A
  git -C "$1" -c user.name=test -c user.email=test@example.invalid -c commit.gpgsign=false commit -qm test
}

demo() {
  local repo=$WORK/${1:-demo}
  git init -q -b main "$repo"
  printf '#!/bin/sh\necho hello\n' >"$repo/hello.sh"
  printf '# Demo\n\nA script that greets.\n' >"$repo/README.md"
  printf '#!/bin/sh\ngrep -q "sh hello.sh" README.md\n' >"$repo/check.sh"
  save "$repo"
}

ticket() {
  board create "task: $1" --body "Repository: $WORK/${4:-demo}, from main
Kind: $2
Goal: README.md says how to run hello.sh.
Done when: $3
Out of scope: every other file
Follows: none

To start this: move the card to Ready. A comment alone starts nothing." \
    --initial-status blocked --assignee "$PROFILE" --skill factory-ticket --max-runtime 15m --max-retries 1 \
    --idempotency-key "task:demo:$1" --completion-contract local-only
}

start() { board unblock "$(id_of "$1")"; }

is() { [ "$2" = "$3" ] || { echo "$1: expected '$3', found '$2'"; exit 1; }; }
has() { case $2 in *"$1"*) ;; *) echo "'$1' is missing in: $(printf '%s' "$2" | tr '\n' ' ' | cut -c1-200)"; exit 1 ;; esac; }
unused() { [ ! -e "$STUB_LOG/$1.args" ] || { echo "$1 was started: $(head -1 "$STUB_LOG/$1.args" | cut -c1-200)"; exit 1; }; }
