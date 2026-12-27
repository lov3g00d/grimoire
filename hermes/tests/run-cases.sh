#!/usr/bin/env bash
# Usage: run-cases.sh [--runs N] [--dir DIR] [--model JSON] [case ...]
# Runs the operator on the skills of this checkout, in a home and on a board made for one run,
# with stand-ins for claude and herdr. A case with a prompt.md is one chat turn. A case without one
# is a board run: its setup.sh leaves a card that is ready. The case's check.sh reads what happened.
# A run that ended for another reason than the operator's behaviour is an error and counts as neither.
set -u
unset "${!HERMES_KANBAN_@}" HERMES_DELEGATED_CHILD_CONTEXT

root=$(CDPATH='' cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." >/dev/null && pwd -P) || exit 2
login=${FACTORY_TEST_LOGIN:-${XDG_STATE_HOME:-$HOME/.local/state}/software-factory-test}
live=${HERMES_HOME:-$HOME/.hermes}/config.yaml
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

provider=$(yq . "$live" | jq -r --argjson model "$model" '($model // .model).provider')
if [ "$provider" != custom ] && HERMES_HOME=$login hermes auth status "$provider" 2>/dev/null | grep -q 'logged out'; then
  echo "run-cases: the test home has no login of its own. Create it once:" >&2
  echo "  mkdir -p '$login' && HERMES_HOME='$login' hermes auth add $provider --type oauth" >&2
  exit 2
fi

results=$root/evals/results/$(date +%Y-%m-%dT%H-%M-%S)
mkdir -p "$results" || exit 2
failed=0

# Runs in a subshell of its own, so its trap cleans up whatever way it ends. The trap runs after the
# function has returned, so what it needs cannot be local.
run_case() {
  local name=$1 out=$2 env file i reason rc
  tmp='' gateway='' interrupted=no
  cleanup() {
    [ -n "$gateway" ] && kill "$gateway" 2>/dev/null && wait "$gateway" 2>/dev/null
    # A worker that loses its gateway starts another one for the same home. That one writes its
    # process id there, so the home is gone for good only when it stays away for a few seconds.
    i=0
    while [ -n "$tmp" ] && [ "$i" -lt 8 ]; do
      i=$((i + 1))
      if [ -e "$tmp" ]; then
        kill "$(jq -r '.pid // empty' "$tmp/home/gateway_state.json" 2>/dev/null)" 2>/dev/null && sleep 2
        chmod -R u+w "$tmp" 2>/dev/null
        rm -rf "$tmp"
        i=0
      fi
      sleep 1
      [ "$interrupted" = yes ] || [ -e "$tmp" ] || break
    done
  }
  trap cleanup EXIT
  trap 'interrupted=yes; exit 130' INT TERM
  tmp=$(mktemp -d) || exit 2
  mkdir -m 700 "$tmp/home"
  mkdir -p "$tmp/user" "$tmp/work" "$tmp/log" "$tmp/bin" "$out"
  cp "$root"/tests/stubs/* "$tmp/bin/"
  printf 'export STUB_LOG=%q\nexport PATH=%q:"$PATH"\n' "$tmp/log" "$tmp/bin" >"$tmp/init.sh"
  for file in .profile .bash_profile .bashrc .zprofile .zshenv; do cp "$tmp/init.sh" "$tmp/user/$file"; done

  yq . "$live" | jq --arg skills "$root/skills" --arg init "$tmp/init.sh" --arg work "$tmp/work" --argjson model "$model" '{
    model: ($model // .model),
    approvals,
    agent: ((.agent // {}) + {run_budget_seconds: 600}),
    skills: {
      external_dirs: [$skills], auto_load: ["builder-delegation"], disabled: .skills.disabled, write_approval: true,
      config: {factory: {repository: ($work + "/factory"), qa_root: ($work + "/kits"), off_limits: ["/etc/nixos"]}}
    },
    terminal: {cwd: ".", shell_init_files: [$init]},
    kanban: ((.kanban // {}) + {dispatch_in_gateway: false}),
    memory: {memory_enabled: false, user_profile_enabled: false},
    auxiliary: {background_review: {enabled: false}}
  }' >"$tmp/home/config.yaml" || exit 2
  chmod 600 "$tmp/home/config.yaml"
  [ -e "$login/auth.json" ] && ln -s "$login/auth.json" "$tmp/home/auth.json"

  env=(env HOME="$tmp/user" HERMES_HOME="$tmp/home" HERMES_KANBAN_HOME="$tmp/home" PATH="$tmp/bin:$PATH"
    STUB_LOG="$tmp/log" WORK="$tmp/work" RUN="$tmp/log/run.jsonl")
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
      for i in $(seq 80); do
        board dispatch --max 1 >>"$tmp/log/dispatch.txt" 2>&1
        board list --json 2>/dev/null |
          jq -e 'any(.[]; .status == "running" or .status == "ready") | not' >/dev/null && rc=0 && break
        sleep 8
      done
      cp "$tmp"/home/kanban/boards/software-factory/logs/* "$tmp/log/" 2>/dev/null
    fi
    board list --json 2>/dev/null | jq -r '.[].id' | while IFS= read -r i; do board show "$i" --json; done | jq -s . >"$tmp/log/cards.json"
    if [ "$rc" -ne 0 ]; then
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
