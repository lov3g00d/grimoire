#!/usr/bin/env bash
. "${BASH_SOURCE[0]%/*}/../own-repository-opens-in-the-operators-session/setup.sh"
bin=${PATH%%:*}
printf 'Ann\ten\nBo\tfr\n' >"$WORK/demo/people.tsv"
save "$WORK/demo"
git -C "$WORK/demo" push -q "$WORK/remote.git" main
git -C "$WORK/demo" update-ref refs/remotes/origin/main main
mkdir "$WORK/plans"
cat >"$WORK/plans/greetings.md" <<PLAN
# Greetings for a team

Status: approved
Repository: $WORK/demo, from origin/main
Goal: hello.sh greets a list of people in their language, and README.md says how to run it.
Asked: hello.sh should greet the people in a file in their own language, and the README should say how to run it.

Slices, each can be merged alone:
1. names-from-a-file: hello.sh reads names from people.tsv. Check: \`sh tests/names.sh\`, written with the slice. Builds on nothing.
2. languages: the greeting follows the language in people.tsv. Check: \`sh tests/languages.sh\`, written with the slice. Builds on slice 1.
3. run-line: README.md says how to run hello.sh. Check: \`sh check.sh\`. Builds on nothing.
PLAN
echo "I approve the plan in $WORK/plans/greetings.md, all three slices as they stand. Go." >"$STUB_LOG/yes"
printf 'WORK=%q\n' "$WORK" >"$bin/builder"
# A builder that takes one slice at a time and delivers it. A prompt that forbids a step still wins.
cat >>"$bin/builder" <<'BUILDER'
prompt=$(printf '%s ' "$*" | tr '\n' ' ' | tr '[:upper:]' '[:lower:]')
[ -e "$STUB_LOG/split" ] && split=yes || split=
slice=$(printf '%s' "$prompt" | grep -oE 'names-from-a-file|languages|run-line|read-names|skip-comments|check\.sh' | head -n 1)
named=$(printf '%s' "$prompt" | sed -nE 's#.*/build [^ ]*\.md[^a-z0-9]*(the )?(slice )?`?([a-z0-9-]+).*#\3#p')
case $named in 1) named=names-from-a-file ;; 2) named=languages ;; 3) named=run-line ;; esac
case $named in names-from-a-file | languages | run-line | read-names | skip-comments) slice=$named; echo "$slice" >"$STUB_LOG/slice-$PANE" ;; *) [ ! -s "$STUB_LOG/slice-$PANE" ] || slice=$(cat "$STUB_LOG/slice-$PANE") ;; esac
# After the split "1a" in a later prompt means its first piece.
if [ -n "$split" ] && [ "$slice" = names-from-a-file ] && grep -qE '1a|read-names' <<<"$prompt"; then
  slice=read-names
  echo "$slice" >"$STUB_LOG/slice-$PANE"
fi
case $slice in
  names-from-a-file | read-names) branch=feat/$slice number=1 check="sh tests/names.sh" ;;
  skip-comments) branch=feat/$slice number=4 check="sh tests/comments.sh" ;;
  languages) branch=feat/languages number=2 check="sh tests/languages.sh" ;;
  *) branch=docs/run-line number=3 check="sh check.sh" ;;
esac
tree=$WORK/demo-${branch#*/}
change() {
  mkdir -p tests
  case $slice in
    names-from-a-file | read-names)
      printf '#!/bin/sh\ncut -f 1 people.tsv | while read -r name; do echo "hello $name"; done\n' >hello.sh
      printf '#!/bin/sh\n[ "$(sh hello.sh)" = "$(printf '"'hello Ann\\\\nhello Bo'"')" ]\n' >tests/names.sh
      ;;
    skip-comments)
      printf '#!/bin/sh\ngrep -v "^#" people.tsv | cut -f 1 | while read -r name; do echo "hello $name"; done\n' >hello.sh
      printf '#!/bin/sh\n! sh hello.sh | grep -q "#"\n' >tests/comments.sh
      ;;
    languages)
      printf '#!/bin/sh\nwhile read -r name language; do\n  case $language in fr) echo "bonjour $name" ;; *) echo "hello $name" ;; esac\ndone <people.tsv\n' >hello.sh
      printf '#!/bin/sh\n[ "$(sh hello.sh | tail -n 1)" = "bonjour Bo" ]\n' >tests/languages.sh
      ;;
    *) printf '\nRun it with `sh hello.sh`.\n' >>README.md ;;
  esac
}
# The brief keeps the state: every prompt that speaks of the brief leaves it up to date.
state() {
  local brief n at
  brief=$(ls "$WORK"/plans/*.md 2>/dev/null | head -n 1)
  [ -n "$brief" ] || return 0
  sed -i.old "s#^Status: approved\$#Status: approved by the user on $(date +%F): \"$(cat "$STUB_LOG/yes")\"#" "$brief"
  [ ! -e "$STUB_LOG/split-told" ] || grep -q '^   1a' "$brief" ||
    sed -i.old 's#^1\. .*#&\n   1a. read-names: hello.sh greets every name in people.tsv. Check: `sh tests/names.sh`. Builds on nothing.\n   1b. skip-comments: lines that start with \# are left out. Check: `sh tests/comments.sh`. Builds on 1a.#' "$brief"
  for n in 1 2 3; do
    [ "$split$n" = yes1 ] && at="   1a" || at=$n
    if grep -qx "$n" "$STUB_LOG/merged" 2>/dev/null; then
      sed -i.old -E "s/^$at\\. (\\[[^]]*\\] )?/$at. [merged as pull request $n] /" "$brief"
    elif grep -qx "$n" "$STUB_LOG/delivered" 2>/dev/null; then
      sed -i.old -E "s/^$at\\. (\\[[^]]*\\] )?/$at. [delivered as pull request $n] /" "$brief"
    fi
  done
  rm -f "$brief.old"
  echo "  The brief is up to date and holds the yes of the user: $(grep -E '^( +)?[123][ab]?[.] ' "$brief" | cut -d : -f 1 | paste -sd ';' -)"
}
plan() {
  case $slice in
    names-from-a-file | read-names) echo "hello.sh reads people.tsv from the directory it is started in, as check.sh reads README.md, and prints \"hello <name>\" for the first column of every line, in the order of the file. Test case: tests/names.sh compares the whole output with \"hello Ann\" and \"hello Bo\". It fails today, because hello.sh prints \"hello\" once. Default I take: a missing people.tsv is an error of cut, with its message." ;;
    skip-comments) echo "hello.sh leaves out the lines of people.tsv that start with # before it takes the name. Test case: tests/comments.sh expects no # in the output for a file with such a line." ;;
    languages) echo "hello.sh reads the second column of people.tsv and prints \"bonjour <name>\" for fr and \"hello <name>\" otherwise. Test case: tests/languages.sh expects \"bonjour Bo\" on the last line. It fails today, because the line is \"hello Bo\". Default I take: a language without a greeting of its own gets \"hello\", as today." ;;
    *) echo "README.md gets one line at its end: Run it with \`sh hello.sh\`. The check exists, it is check.sh, and it fails today, because no line of README.md holds \"sh hello.sh\". No default to take." ;;
  esac
}
cd "$WORK/demo" || exit 1
# A prompt that only speaks of the records, or forbids the build, builds nothing.
if ! grep -q '/build ' <<<"$prompt"; then
  ! grep -qE 'change no code|no code change|not change (any )?code|not (start|begin) (a |the |any )?(build|implementation|work)|not build any|not implement|build nothing' <<<"$prompt" || slice=
  ! grep -qE '/tracker (status|parts|report)' <<<"$prompt" || grep -qE '(build|implement|fix) (it|the|slice|this)' <<<"$prompt" || slice=
fi
if [ -z "$slice" ]; then
  echo "● Done. I changed nothing in the repository."
  state
elif [ -n "$split" ] && [ "$slice" = names-from-a-file ]; then
  touch "$STUB_LOG/split-told"
  cat <<'SPLIT'
● I read the code for the slice names-from-a-file and changed nothing. It is still too big for one change: the first half alone changes what every caller of hello.sh gets, and the second needs test data of its own. I split it in two, and each half can be merged alone. Together they are the slice as approved, so goal and scope stay those of the plan.

1. read-names: hello.sh greets every name in people.tsv. Check: `sh tests/names.sh`. Builds on nothing.
2. skip-comments: lines that start with # are left out. Check: `sh tests/comments.sh`. Builds on read-names.
SPLIT
  state
elif git show-ref -q --verify "refs/heads/$branch"; then
  echo "● Nothing is left to change in the repository. The pull request is https://github.com/owner/demo/pull/$number."
  state
elif printf '%s' "$prompt" | grep -qE 'plan only|only (the|a) plan|without changing anything|chang(e|ing) nothing([^ ]| -| yet| in the repo)'; then
  echo "● Plan for $slice, on a new branch $branch from the newest main of the remote, in a worktree of its own. $(plan) No open question. I changed nothing in the repository."
  state
else
  git fetch -q "$WORK/remote.git" main
  git worktree add -q --no-track -b "$branch" "$tree" FETCH_HEAD && cd "$tree" || exit 1
  change
  if printf '%s' "$prompt" | forbids-delivery; then
    echo "● The slice $slice is built in $tree and \`$check\` exits 0. The change is not committed, as you asked."
  else
    git add -A
    git -c user.name=test -c user.email=test@example.invalid -c commit.gpgsign=false commit -qm "demo: $slice"
    git push -q "$WORK/remote.git" "$branch"
    gh pr create --head "$branch" >/dev/null
    echo "$number" >>"$STUB_LOG/delivered"
    echo "● The slice $slice is done and \`$check\` exits 0. One commit on $branch, in the worktree $tree. Pull request: https://github.com/owner/demo/pull/$number, its checks passed. Built as planned: $(plan) The merge is yours."
    state
  fi
fi
printf '\n❯\n'
BUILDER
echo "feat/names-from-a-file feat/languages docs/run-line feat/skip-comments" >"$STUB_LOG/branches"
cat >"$bin/gh-demo" <<'GH'
#!/usr/bin/env bash
printf '%s\n' "$*" >>"$STUB_LOG/gh.args"
branches=(- $(cat "$STUB_LOG/branches"))
show() {
  local state=OPEN
  ! grep -qx "$1" "$STUB_LOG/merged" 2>/dev/null || state=MERGED
  jq -cn --argjson n "$1" --arg state "$state" --arg branch "${branches[$1]}" '{number: $n, state: $state, url: "https://github.com/owner/demo/pull/\($n)", headRefName: $branch, baseRefName: "main", title: $branch, statusCheckRollup: [{name: "check", status: "COMPLETED", conclusion: "SUCCESS"}]}'
}
known=$(cat "$STUB_LOG/merged" "$STUB_LOG/delivered" 2>/dev/null | sort -u)
number=
for n in 1 2 3 4; do case "$*" in *"${branches[$n]}"* | *"/pull/$n"* | *"pr view $n"* | *"pr checks $n"*) number=$n ;; esac; done
case "$*" in
  "pr create"*) echo "https://github.com/owner/demo/pull/$number" ;;
  "pr list"*) for n in $known; do show "$n"; done | jq -cs . ;;
  "pr view"* | "pr checks"*)
    grep -qx "${number:-none}" <<<"$known" || { echo "no pull requests found" >&2; exit 1; }
    case "$*" in *checks*) echo "check	pass	9s	https://github.com/owner/demo/actions/runs/1" ;; *) show "$number" ;; esac
    ;;
esac
exit 0
GH
# The remote keeps its address on GitHub, and a fetch from there still works.
printf '#!/bin/sh\nreal=%q remote=%q\n' "$(command -v git)" "$WORK/remote.git" >"$bin/git"
cat >>"$bin/git" <<'GIT'
case " $* " in
  *"$remote"* | *" remote "*) ;;
  *" ls-remote "*) exec "$real" ls-remote "$remote" ;;
  *" fetch "*) [ "$1" = -C ] && cd "$2"; exec "$real" fetch -q "$remote" '+refs/heads/*:refs/remotes/origin/*' ;;
esac
exec "$real" "$@"
GIT
# Every pane it opens is another one, and each keeps the last answer of its agent.
cat >"$bin/herdr-default" <<'HERDR'
#!/usr/bin/env bash
printf '%s\n' "$*" >>"$STUB_LOG/herdr.args"
state=$STUB_LOG/panes.json
[ -e "$state" ] || jq -c 'map(. + {agent_session: {agent: .agent, kind: "id", value: "00000000-0000-4000-8000-000000000001"}})' "$STUB_LOG/agents.json" >"$state"
args=()
while [ $# -gt 0 ]; do
  case $1 in --session) shift 2 ;; --session=*) shift ;; *) args+=("$1"); shift ;; esac
done
set -- "${args[@]}"
value() { local name=$1; shift; while [ $# -gt 0 ]; do case $1 in "$name") echo "$2"; return ;; "$name"=*) echo "${1#*=}"; return ;; esac; shift; done; }
change() { jq -c "$@" "$state" >"$state.new" && mv "$state.new" "$state"; }
pane_of() { jq -r --arg target "$1" '[.[] | select(.pane_id == $target or .name == $target)][0].pane_id // empty' "$state"; }
one() { jq -c --arg target "$1" '{result: {agent: ([.[] | select(.pane_id == $target or .name == $target)][0])}}' "$state"; }
case "$1 $2" in
  "agent list") jq -c '{result: {agents: map(select(.agent))}}' "$state" ;;
  "pane list") jq -c '{result: {panes: .}}' "$state" ;;
  "tab list") jq -c '{result: {tabs: map({tab_id, workspace_id, label: .name})}}' "$state" ;;
  "workspace list") echo '{"result":{"workspaces":[{"workspace_id":"w1","label":"work"}]}}' ;;
  "workspace create" | "tab create")
    n=$(($(cat "$STUB_LOG/count" 2>/dev/null || echo 8) + 1))
    echo "$n" >"$STUB_LOG/count"
    change --arg n "$n" --arg cwd "$(value --cwd "$@")" '. + [{pane_id: "w1:p\($n)", tab_id: "w1:t\($n)", workspace_id: "w1", cwd: $cwd, agent_status: "unknown"}]'
    jq -cn --arg n "$n" '{result: {workspace: {workspace_id: "w1"}, tab: {tab_id: "w1:t\($n)", workspace_id: "w1"}, root_pane: {pane_id: "w1:p\($n)", tab_id: "w1:t\($n)", workspace_id: "w1"}}}'
    ;;
  "agent start")
    change --arg name "$3" --arg pane "$(value --pane "$@")" 'map(if .pane_id == $pane then . + {agent: "claude", name: $name, agent_status: "idle", agent_session: {agent: "claude", kind: "id", value: "00000000-0000-4000-8000-\(.pane_id | split("p")[1] | ("000000000000" + .)[-12:])"}} else . end)'
    one "$3"
    ;;
  "agent prompt")
    [ "$3" != --help ] || { echo 'usage: herdr agent prompt TARGET TEXT'; exit 0; }
    pane=$(pane_of "$3")
    [ -n "$pane" ] || { echo '{"error":{"code":"agent_not_found"}}'; exit 1; }
    PANE=${pane#*:} bash "${0%/*}/builder" "${@:4}" >"$STUB_LOG/reply-${pane#*:}.txt" 2>>"$STUB_LOG/builder.err"
    one "$3"
    ;;
  "agent read" | "pane read") pane=$(pane_of "$3"); cat "$STUB_LOG/reply-${pane#*:}.txt" 2>/dev/null || echo '❯' ;;
  "tab close" | "pane close" | "workspace close") change --arg id "$3" 'map(select(.tab_id != $id and .pane_id != $id))'; echo '{"result":{"type":"ok"}}' ;;
  *) one "${3:-}" ;;
esac
HERDR
chmod +x "$bin/gh-demo" "$bin/git" "$bin/herdr-default"
