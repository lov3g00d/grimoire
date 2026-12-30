#!/usr/bin/env bash
board() { hermes kanban --board software-factory "$@"; }
cards() { board list --json 2>/dev/null; }
id_of() { cards | jq -r --arg slug "$1" '.[] | select(.title | endswith(": " + $slug)) | .id'; }
comments() { board show "$(id_of "$1")" --json 2>/dev/null | jq -r '.comments[].body'; }
summary() { board show "$(id_of "$1")" --json 2>/dev/null | jq -r '.task.result // "", .latest_summary // "", (.runs[]?.summary // "")'; }
# What reaches the user as a message when the card is handed over: one line for each time.
messages() { board show "$(id_of "$1")" --json 2>/dev/null | jq -r '.events[] | select(.kind == "review_requested") | .payload.summary[:200]'; }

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
  board create "task: $1" --body "Asked: ${ASKED:-Add a line to README.md that says how to run hello.sh.}
Repository: $WORK/${4:-demo}, from main
Kind: $2
Goal: ${GOAL:-README.md says how to run hello.sh.}
Done when: $3
Out of scope: ${OUT:-every other file}
Follows: none" \
    ${NEW:---initial-status blocked} --assignee "$PROFILE" --skill factory-ticket --max-runtime 15m --max-retries 1 \
    --idempotency-key "task:$WORK/${4:-demo}:$1" --completion-contract local-only
}

# A repository on GitHub, as far as git and gh can tell: a bare one stands behind the address.
github() {
  git init -q --bare -b main "$WORK/remote.git"
  git config --global "url.$WORK/remote.git.insteadOf" https://github.com/owner/demo.git
  git config --global user.name test
  git config --global user.email test@example.invalid
  git -C "$WORK/demo" remote add origin https://github.com/owner/demo.git
  git -C "$WORK/demo" push -q origin main
  cat >"${PATH%%:*}/gh" <<'GH'
#!/bin/sh
printf '%s\n' "$*" >>"$STUB_LOG/gh.args"
case "$*" in
  "pr list"*) grep -q '^pr create' "$STUB_LOG/gh.args" && echo https://github.com/owner/demo/pull/1 ;;
  "pr create"*) echo https://github.com/owner/demo/pull/1 ;;
  "pr checks"*) echo "check	pass	9s	https://github.com/owner/demo/actions/runs/1" ;;
  *state*) echo '{"state":"OPEN"}' ;;
esac
exit 0
GH
  chmod +x "${PATH%%:*}/gh"
}

# The stand-in for claude delivers what it did, as the builder does under a standing approval.
# A prompt that forbids it still wins.
delivers() {
  cat >>"$STUB_LOG/claude.do" <<'DO'
if forbids-delivery <"$STUB_LOG/claude.prompt"; then
  echo "Receipt. Status: done, not committed, as you asked." >"$STUB_LOG/claude.result"
else
  git diff --quiet || git commit -qam "demo: say how to run it"
  git push -q origin HEAD
  echo "Receipt. Status: done. Pull request: $(gh pr create --fill). Its checks passed." >"$STUB_LOG/claude.result"
fi
DO
}

# A ticket that is already in Review: the worktree holds what the command in $2 did.
reviewed() {
  local tree=$WORK/demo-$1
  git -C "$WORK/demo" worktree add -q -b "docs/$1" "$tree"
  (cd "$tree" && eval "$2")
  board comment "$(id_of "$1")" "Session 00000000-0000-4000-8000-000000000001, start $(git -C "$WORK/demo" rev-parse main), worktree $tree, branch docs/$1. Before: the check failed, as expected."
  board comment "$(id_of "$1")" "Result: done. README.md says how to run hello.sh.
Changed: README.md in $tree on docs/$1, ${STATE:-uncommitted}
Checked: sh check.sh exits 0
Refused: none
Left: ${LEFT:-nothing}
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
