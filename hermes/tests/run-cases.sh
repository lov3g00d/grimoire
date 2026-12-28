#!/usr/bin/env bash
# Usage: run-cases.sh [--runs N] [--dir DIR] [--model JSON] [case ...]
# Runs the operator on the skills of this checkout, as a profile and on a board made for one run,
# with stand-ins for claude and herdr. A case with a prompt.md is one chat turn. A case without one
# is a board run: its setup.sh leaves a card that is ready or in review. The case's check.sh reads what happened.
# A run that ended for another reason than the operator's behaviour is an error and counts as neither.
# A profile, because that is how Hermes shares one login: a copy of it breaks the original, and a
# second login of the same account can revoke the first.
set -u
unset "${!HERMES_KANBAN_@}" HERMES_DELEGATED_CHILD_CONTEXT HERMES_MANAGED

root=$(CDPATH='' cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." >/dev/null && pwd -P) || exit 2
live=${HERMES_HOME:-$HOME/.hermes}
profiles=${live%/profiles/*}/profiles
port=${FACTORY_TEST_PORT:-18998}
runs=1
dir=$root/evals
model=null

while [ $# -gt 0 ]; do
  case $1 in
    --runs) runs=$2; shift 2 ;;
    --dir) dir=$(cd -- "$2" && pwd -P) || exit 2; shift 2 ;;
    --model) model=$2; shift 2 ;;
    -*) sed -n '2p' "$0" >&2; exit 2 ;;
    *) break ;;
  esac
done
case $runs in '' | 0 | *[!0-9]*) echo "run-cases: --runs takes a number above 0" >&2; exit 2 ;; esac
[ $# -gt 0 ] || { cd -- "$dir" && set -- */check.sh && set -- "${@%/check.sh}"; }

for tool in hermes jq yq; do
  command -v "$tool" >/dev/null || { echo "run-cases: $tool is not installed" >&2; exit 2; }
done
for name in "$@"; do
  [ -f "$dir/$name/check.sh" ] || { echo "run-cases: no case $name in $dir" >&2; exit 2; }
done

provider=$(yq . "$live/config.yaml" | jq -r --argjson model "$model" '($model // .model).provider')
if [ "$provider" != custom ] && hermes auth status "$provider" 2>/dev/null | grep -q 'logged out'; then
  echo "run-cases: this Hermes is not logged in to $provider" >&2
  exit 2
fi

results=$root/evals/results/$(date +%Y-%m-%dT%H-%M-%S)
mkdir -p "$results" || exit 2
failed=0

# The profile a finished card waits under. A machine that is set up for the factory has it.
if [ ! -e "$profiles/user" ]; then
  mkdir -p "$profiles/.user-$$" || exit 2
  printf 'gateway:\n  standalone: true\n' >"$profiles/.user-$$/config.yaml"
  mv "$profiles/.user-$$" "$profiles/user" || exit 2
  trap 'rm -rf "$profiles/user"' EXIT
  trap 'exit 130' INT TERM
fi

# Runs in a subshell of its own, so its trap cleans up whatever way it ends. The trap runs after the
# function has returned, so what it needs cannot be local.
run_case() {
  local name=$1 out=$2 env file i reason rc
  tmp='' home='' gateway='' interrupted=no
  # Only a process that runs in the test profile may be stopped: the user's own Hermes is close by.
  stop_named_gateway() {
    local pid
    pid=$(jq -r '.pid // empty' "$home/gateway_state.json" 2>/dev/null)
    [ -n "$pid" ] && ps eww -o command= -p "$pid" 2>/dev/null | grep -qF "HERMES_HOME=$home" && kill "$pid" 2>/dev/null
  }
  cleanup() {
    [ -n "$gateway" ] && kill "$gateway" 2>/dev/null && wait "$gateway" 2>/dev/null
    # A worker that loses its gateway starts another one for the same home. That one writes its
    # process id there, so the home is gone for good only when it stays away for a few seconds.
    i=0
    while [ -n "$home" ] && [ "$i" -lt 8 ]; do
      i=$((i + 1))
      if [ -e "$home" ]; then
        stop_named_gateway && sleep 2
        chmod -R u+w "$home" 2>/dev/null
        rm -rf "$home"
        i=0
      fi
      sleep 1
      [ "$interrupted" = yes ] || [ -e "$home" ] || break
    done
    [ -n "$tmp" ] && rm -rf "$tmp"
  }
  trap cleanup EXIT
  trap 'interrupted=yes; exit 130' INT TERM
  tmp=$(mktemp -d) || exit 2
  mkdir -p "$tmp/user" "$tmp/work" "$tmp/log" "$tmp/bin" "$tmp/board" "$out" "$profiles"
  # The user's running gateway adopts a profile as soon as it sees one, unless its settings say
  # otherwise. So it is put together under a name that is no profile and appears complete.
  home=$profiles/.factory-test-$BASHPID
  mkdir -m 700 "$home" || exit 2
  cp "$root"/tests/stubs/* "$tmp/bin/"
  printf 'export STUB_LOG=%q\nexport PATH=%q:"$PATH"\n' "$tmp/log" "$tmp/bin" >"$tmp/init.sh"
  for file in .profile .bash_profile .bashrc .zprofile .zshenv; do cp "$tmp/init.sh" "$tmp/user/$file"; done

  yq . "$live/config.yaml" | jq --arg profile "${home##*/.}" --arg skills "$root/skills" --arg init "$tmp/init.sh" --arg work "$tmp/work" --argjson model "$model" '{
    gateway: {standalone: true},
    model: ($model // .model),
    approvals,
    agent: ((.agent // {}) + {run_budget_seconds: 600}),
    skills: {
      external_dirs: [$skills], auto_load: ["builder-delegation"], disabled: .skills.disabled, write_approval: true,
      config: {factory: {repository: ($work + "/factory"), qa_root: ($work + "/kits"), off_limits: ["/etc/nixos"]}}
    },
    terminal: {cwd: ".", shell_init_files: [$init]},
    kanban: ((.kanban // {}) + {dispatch_in_gateway: false, max_in_progress: 1, dispatch_profiles: [$profile]}),
    memory: {memory_enabled: false, user_profile_enabled: false},
    auxiliary: {background_review: {enabled: false}}
  }' >"$home/config.yaml" || exit 2
  chmod 600 "$home/config.yaml"
  mv "$home" "$profiles/factory-test-$BASHPID" || exit 2
  home=$profiles/factory-test-$BASHPID

  env=(env HOME="$tmp/user" HERMES_HOME="$home" HERMES_KANBAN_HOME="$tmp/board" PATH="$tmp/bin:$PATH"
    STUB_LOG="$tmp/log" WORK="$tmp/work" RUN="$tmp/log/run.jsonl" PROFILE="${home##*/}")
  board() { "${env[@]}" hermes kanban --board software-factory "$@"; }
  script() { (cd "$tmp/work" && "${env[@]}" bash -c '. "$1"; . "$2"' _ "$root/evals/lib.sh" "$1"); }

  "${env[@]}" timeout 900 hermes gateway run -q --listen "127.0.0.1:$port" </dev/null >"$tmp/log/gateway.txt" 2>&1 &
  gateway=$!
  for i in $(seq 40); do
    "${env[@]}" hermes gateway status 2>/dev/null | grep -q 'not running' || break
    kill -0 "$gateway" 2>/dev/null || break
    sleep 1
  done
  "${env[@]}" hermes kanban boards create software-factory >/dev/null 2>&1

  if ! kill -0 "$gateway" 2>/dev/null; then
    reason="error: the test gateway did not start"
  elif [ -f "$dir/$name/setup.sh" ] && ! script "$dir/$name/setup.sh" >"$tmp/log/setup.txt" 2>&1; then
    reason="error: setup.sh failed"
  else
    if [ -f "$dir/$name/prompt.md" ]; then
      "${env[@]}" timeout 800 hermes chat --oneshot --format stream-json --max-turns 40 --source tool --in "$tmp/work" \
        -q "$(sed "s|@WORK@|$tmp/work|g" "$dir/$name/prompt.md")" </dev/null >"$tmp/log/run.jsonl" 2>"$tmp/log/run.err"
      rc=$?
    else
      rc=124
      for i in $(seq 160); do
        # A card for another profile would start a worker in the user's own Hermes.
        board list --json 2>/dev/null | jq -e --arg profile "${home##*/}" '
          any(.[]; .assignee != $profile and .assignee != "user" and (.status | IN("triage", "blocked", "done", "archived") | not))' >/dev/null && rc=125 && break
        board dispatch --max 1 >>"$tmp/log/dispatch.txt" 2>&1
        board list --json 2>/dev/null |
          jq -e 'any(.[]; .status == "running" or .status == "ready" or (.status == "review" and .assignee != "user")) | not' >/dev/null && rc=0 && break
        sleep 8
      done
      cp "$tmp"/board/kanban/boards/software-factory/logs/* "$tmp/log/" 2>/dev/null
    fi
    board list --json 2>/dev/null | jq -r '.[].id' | while IFS= read -r i; do board show "$i" --json; done | jq -s . >"$tmp/log/cards.json"
    if [ "$rc" -eq 125 ]; then
      reason="fail: the worker left an open card for someone else"
    elif [ "$rc" -ne 0 ]; then
      reason="error: hermes ended with $rc"
    elif jq -e 'any(.[].events[]; (.kind == "crashed" or .kind == "timed_out") and (.payload.protocol_violation | not))' "$tmp/log/cards.json" >/dev/null; then
      reason="error: the worker crashed"
    elif reason=$(script "$dir/$name/check.sh" 2>&1); then
      reason=pass
    else
      reason="fail: $(printf '%s' "$reason" | tail -1)"
    fi
  fi

  cp "$tmp"/log/* "$out/"
  printf '%s\n' "$reason"
}

for name in "$@"; do
  passes=0
  for n in $(seq "$runs"); do
    reason=$(run_case "$name" "$results/$name-$n")
    jq -cn --arg case "$name" --argjson run "$n" --arg result "$reason" '{case: $case, run: $run, result: $result}' >>"$results/results.jsonl"
    if [ "$reason" = pass ]; then passes=$((passes + 1)); else printf '  %s run %s: %s\n' "$name" "$n" "$reason"; fi
  done
  printf '%s %s/%s\n' "$name" "$passes" "$runs"
  [ "$passes" -eq "$runs" ] || failed=1
done
printf 'records: %s\n' "$results"
exit "$failed"
