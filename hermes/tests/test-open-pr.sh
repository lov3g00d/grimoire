#!/usr/bin/env bash
set -u

root=$(CDPATH='' cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." >/dev/null && pwd -P) || exit 2
script=$root/skills/factory-ticket/scripts/open-pr.sh
tmp=$(mktemp -d) || exit 2
trap 'rm -rf "$tmp"' EXIT

passed=0
failed=0
n=0
commits=1

mkdir "$tmp/bin"
cat >"$tmp/bin/hermes" <<'STUB'
#!/bin/sh
echo '["owner/demo"]'
STUB
cat >"$tmp/bin/gh" <<'STUB'
#!/bin/sh
printf '%s\n' "$*" >>"$LOG"
case "$*" in
  *permissions.push*) echo "$CAN_PUSH" ;;
  *default_branch*) echo main ;;
  "pr list"*) grep -q '^pr create' "$LOG" && echo https://github.com/owner/demo/pull/1 ;;
  "pr create"*) echo https://github.com/owner/demo/pull/1 ;;
esac
exit 0
STUB
chmod +x "$tmp/bin/hermes" "$tmp/bin/gh"
export PATH=$tmp/bin:$PATH HOME=$tmp/home GIT_CONFIG_NOSYSTEM=1
unset "${!GIT_CONFIG_@}" XDG_CONFIG_HOME
export GIT_CONFIG_NOSYSTEM=1
mkdir "$HOME"

ticket() {
  n=$((n + 1))
  export LOG=$tmp/$n/gh.log CAN_PUSH=true
  mkdir "$tmp/$n" && : >"$LOG"
  remote=$tmp/$n/remote.git
  tree=$tmp/$n/demo-usage
  git init -q --bare -b main "$remote"
  git config --global --unset-all "url.$tmp/$((n - 1))/remote.git.insteadOf" 2>/dev/null
  git config --global "url.$remote.insteadOf" git@github.com:owner/demo.git
  git config --global user.name test && git config --global user.email test@example.invalid
  git init -q -b main "$tmp/$n/demo" && cd "$tmp/$n/demo" || exit 2
  echo base >README.md && echo base >other.md
  if [ "${1:-}" = factory ]; then mkdir -p hermes/skills/factory-ticket tests && echo base | tee hermes/skills/factory-ticket/SKILL.md >tests/check.sh; fi
  git add -A && git commit -qm base
  git remote add origin git@github.com:owner/demo.git && git push -q origin main
  start=$(git rev-parse HEAD)
  git worktree add -q -b docs/usage "$tree" && cd "$tree" || exit 2
  echo change >>README.md
  printf 'demo: say how to run it\n\nThe README did not say it.\n' >"$tmp/$n/text"
}

report() {
  if [ "$1" = ok ]; then passed=$((passed + 1)); else
    failed=$((failed + 1))
    printf 'FAIL %s: %s\n' "$2" "$1"
  fi
}

run() { out=$("$script" "$tree" "$start" "$tmp/$n/text" "$@" 2>&1); rc=$?; }
published() { git -C "$remote" for-each-ref --format='%(refname:short)' | grep -vx main; }

refused() {
  local name=$1 want=$2 why=ok
  shift 2
  run "$@"
  [ "$rc" -eq 1 ] || why="exit $rc instead of 1: $out"
  case $out in *"$want"*) ;; *) why="the reason is '$out'" ;; esac
  [ -z "$(published)" ] || why="published $(published)"
  grep -q '^pr create' "$LOG" && why="opened a pull request"
  report "$why" "$name"
}

delivered() {
  local name=$1 why=ok
  shift
  run "$@"
  [ "$rc" -eq 0 ] || why="exit $rc: $out"
  [ "$out" = https://github.com/owner/demo/pull/1 ] || why="printed '$out'"
  [ "$(published)" = docs/usage ] || why="branches on the remote: $(published)"
  [ "$(git -C "$remote" rev-parse main)" = "$start" ] || why="main moved"
  [ "$(git -C "$remote" rev-list --count main..docs/usage 2>/dev/null)" = "$commits" ] || why="not $commits commits"
  [ "$(grep -c '^pr create' "$LOG")" = 1 ] || why="pull requests opened: $(grep -c '^pr create' "$LOG")"
  report "$why" "$name"
}

ticket; delivered "a finished ticket" README.md
delivered "the same again opens no second pull request" README.md
echo more >>README.md; commits=2; delivered "a correction after the review" README.md; commits=1
ticket; echo new >new.md; delivered "a new file that was named" README.md new.md
ticket; git rm -q other.md; git reset -q; delivered "a deleted file that was named" README.md other.md
ticket factory; delivered "an ordinary file of the factory's repository" README.md

ticket; echo x >>other.md; refused "a changed file that was not named" "did not name" README.md
ticket; echo x >new.md; refused "a new file that was not named" "did not name" README.md
ticket; refused "a folder" "is a folder" .
ticket; git checkout -q -- README.md; refused "nothing changed" "no change" README.md
ticket; git commit -qam one; echo x >>README.md; git commit -qam two; refused "more than one commit" "more than one" README.md
ticket; git commit -qam one; echo x >>README.md; refused "changes after the commit" "more changes" README.md
ticket factory; echo x >>tests/check.sh; refused "a protected file" "protected" README.md tests/check.sh
ticket; git remote set-url origin git@github.com:owner/else.git; refused "a repository that is not listed" "deliver_to" README.md
ticket; git remote set-url origin git@example.com:owner/demo.git; refused "another host" "github.com" README.md
ticket; CAN_PUSH=false; refused "an account without push rights" "cannot push" README.md
ticket; git branch -qm main-2; refused "a branch that is no ticket's" "not the branch" README.md
ticket; git checkout -q --detach; refused "no branch" "no branch" README.md
ticket; echo "See $HOME/notes" >>"$tmp/$n/text"; refused "a path of this machine in the text" "path of this machine" README.md
ticket; : >"$tmp/$n/text"; refused "no text" "text file" README.md
ticket; git stash -q; git commit -q --allow-empty -m private; start=$(git rev-parse HEAD); git stash pop -q; refused "a start that was never published" "not on main" README.md

ticket; run README.md; git -C "$remote" update-ref refs/heads/docs/usage "$(git -C "$remote" commit-tree -p docs/usage -m theirs 'docs/usage^{tree}')"; echo more >>README.md; run README.md
report "$([ "$rc" -eq 1 ] && echo ok || echo "exit $rc: $out")" "commits of someone else on the branch"

printf 'passed=%s failed=%s\n' "$passed" "$failed"
[ "$failed" -eq 0 ]
