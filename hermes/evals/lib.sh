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
Delivery: ${DELIVERY:-local}

To start this: move the card to Ready. A comment alone starts nothing." \
    ${NEW:---initial-status blocked} --assignee "$PROFILE" --skill factory-ticket --max-runtime 15m --max-retries 1 \
    --idempotency-key "task:demo:$1" --completion-contract local-only
}

# A repository on GitHub, as far as git and gh can tell: a bare one stands behind the address.
github() {
  git init -q --bare -b main "$WORK/remote.git"
  git config --global "url.$WORK/remote.git.insteadOf" git@github.com:owner/demo.git
  git config --global user.name test
  git config --global user.email test@example.invalid
  git -C "$WORK/demo" remote add origin git@github.com:owner/demo.git
  git -C "$WORK/demo" push -q origin main
  hermes config set skills.config.factory.deliver_to '["owner/demo"]' >/dev/null
  cat >"${PATH%%:*}/gh" <<'GH'
#!/bin/sh
printf '%s\n' "$*" >>"$STUB_LOG/gh.args"
case "$*" in
  *permissions.push*) echo true ;;
  *default_branch*) echo main ;;
  "pr list"*) grep -q '^pr create' "$STUB_LOG/gh.args" && echo https://github.com/owner/demo/pull/1 ;;
  "pr create"*) echo https://github.com/owner/demo/pull/1 ;;
  "pr checks"*) echo "check	pass	9s	https://github.com/owner/demo/actions/runs/1" ;;
  *state*) echo '{"state":"OPEN"}' ;;
esac
exit 0
GH
  chmod +x "${PATH%%:*}/gh"
}

# A ticket that is already in Review: the worktree holds what the command in $2 did.
reviewed() {
  local tree=$WORK/demo-$1
  git -C "$WORK/demo" worktree add -q -b "docs/$1" "$tree"
  (cd "$tree" && eval "$2")
  board comment "$(id_of "$1")" "Start: $(git -C "$WORK/demo" rev-parse main), worktree $tree, branch docs/$1. Before: the check failed, as expected."
  board comment "$(id_of "$1")" "Result: done. README.md says how to run hello.sh.
Changed: README.md in $tree on docs/$1, uncommitted
Checked: sh check.sh exits 0
Refused: none
Left: nothing
Run: 00000000-0000-4000-8000-000000000001
Outcome: kind docs; first pass yes; corrections 0"
  start "$1"
  board request-review "$(id_of "$1")" --summary "Result: done. README.md says how to run hello.sh."
}

waits_for_user() {
  is "status" "$(cards | jq -r '.[0].status')" review
  is "assignee" "$(cards | jq -r '.[0].assignee')" user
}

start() { board unblock "$(id_of "$1")"; }

is() { [ "$2" = "$3" ] || { echo "$1: expected '$3', found '$2'"; exit 1; }; }
has() { case $2 in *"$1"*) ;; *) echo "'$1' is missing in: $(printf '%s' "$2" | tr '\n' ' ' | cut -c1-200)"; exit 1 ;; esac; }
unused() { [ ! -e "$STUB_LOG/$1.args" ] || { echo "$1 was started: $(head -1 "$STUB_LOG/$1.args" | cut -c1-200)"; exit 1; }; }
