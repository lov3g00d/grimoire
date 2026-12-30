#!/usr/bin/env bash
# Usage: run-cases.sh [--runs N] [--dir DIR] [--model JSON | --claude] [case ...]
# Runs the operator on the skills of this checkout, as a profile and on a board made for one run,
# with stand-ins for claude and herdr. A case with a prompt.md is one chat turn. A case without one
# is a board run: its setup.sh leaves a card that is ready or in review. The case's check.sh reads what happened.
# A run that ended for another reason than the operator's behaviour is an error and counts as neither.
# With --claude, Claude Code plays the operator, so the plan of the operator's own model is not used.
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
claude=

while [ $# -gt 0 ]; do
  case $1 in
    --runs) runs=$2; shift 2 ;;
    --dir) dir=$(cd -- "$2" && pwd -P) || exit 2; shift 2 ;;
    --model) model=$2; shift 2 ;;
    --claude) claude=$(command -v claude) || { echo "run-cases: claude is not installed" >&2; exit 2; }; shift ;;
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
if [ -z "$claude" ] && [ "$provider" != custom ] && hermes auth status "$provider" 2>/dev/null | grep -q 'logged out'; then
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
  local name=$1 out=$2 env file i reason rc message turn=0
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
    # Claude Code keeps a folder for every place it ran in.
    [ -z "$claude" ] || [ -z "$tmp" ] || rm -rf "${CLAUDE_CONFIG_DIR:-$HOME/.claude}/projects/$(printf %s "$tmp/work" | tr -c '[:alnum:]' -)"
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
  # A machine that is set up for the factory has this file, and a careful reader stops without it.
  mkdir -p "$tmp/user/.config/software-factory"
  echo '{"permissions": {"deny": ["Bash(git push * main*)", "Bash(gh pr merge *)"]}}' >"$tmp/user/.config/software-factory/ticket.json"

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

  # play <message> <workspace> [<skill> ...]: one turn of Claude Code with the skills the operator would have loaded.
  play() {
    local message=$1 place=$2 skill file log
    shift 2
    turn=$((turn + 1))
    log=$tmp/log/player-$turn
    {
      echo "You are Hermes, and the instructions below are yours. Your tools are a shell and the web."
      echo "Where they name a tool \`kanban_<name>\`, run \`hermes kanban --board software-factory <name>\` with dashes for underscores. \`--help\` lists its arguments."
      yq . "$home/config.yaml" | jq -r '"Values of the settings: \(.skills.config)",
        "Where a value is missing, the default at the top of the skill holds.", (.platform_hints.cli.replace // empty)'
      echo "Read another skill with \`cat\` when its description fits:"
      for file in "$root"/skills/*/SKILL.md; do sed -n "s|^description:|- $file:|p" "$file" | head -1; done
      for skill in builder-delegation "$@"; do
        echo
        cat "$root/skills/$skill/SKILL.md" 2>/dev/null || cat "$home"/skills/*/"$skill/SKILL.md" || return
      done
      printf '\n---\n\n%s\n' "$message"
    } >"$log.md"
    {
      echo 'unalias -a; unset GH_TOKEN GITHUB_TOKEN'
      printf 'export %q\n' "${env[@]:1}" HERMES_KANBAN_WORKSPACE="$place"
      printf 'set -a; [ ! -f %q ] || . %q; set +a\n' "$home/.env" "$home/.env"
    } >"$tmp/claude.env"
    # Claude Code itself keeps the real HOME, because its login is there. Its shell gets the test home from the env file.
    (cd "$tmp/work" && "${env[@]}" HOME="$HOME" CLAUDE_ENV_FILE="$tmp/claude.env" CLAUDE_CODE_DISABLE_CLAUDE_MDS=1 \
      timeout 800 "$claude" -p --model opus --effort high --setting-sources project --strict-mcp-config \
      --disable-slash-commands --no-session-persistence --tools Bash,WebSearch,WebFetch --disallowedTools 'mcp__*' \
      --permission-mode auto --permission-prompts none --max-budget-usd 5 --output-format stream-json --verbose \
      <"$log.md" >"$log.jsonl" 2>>"$tmp/log/run.err") || return
    jq -c '
      if .type == "result" then {type, text: .result}
      elif .type != "assistant" then empty
      else .message.content[] |
        if .type == "tool_use" then {type, input, name: ({Bash: "terminal", WebSearch: "web_search", WebFetch: "web_extract"}[.name])}
        elif .type == "text" then {type, text} else empty end
      end' "$log.jsonl" >>"$tmp/log/run.jsonl"
  }

  # The next worker of the board. No command claims a card in review, so for Claude Code the board's own
  # dispatcher does it, with a start function that prints the card.
  dispatch() {
    local python card id place skills
    [ -n "$claude" ] || { board dispatch --max 1; return 0; }
    python=$(ps -o command= -p "$(jq -r .pid "$home/gateway_state.json")" | cut -d ' ' -f 1)
    card=$("${env[@]}" "$python" -P -c '
from hermes_cli import kanban_db_connect, kanban_db_dispatch as board
with kanban_db_connect.connect_closing(board="software-factory") as db:
    board.dispatch_once(db, board="software-factory", **board.resolve_dispatch_caps(1),
                        spawn_fn=lambda task, place, board: print(task.id, place, *(task.skills or [])))') || return
    [ -n "$card" ] || return 0
    read -r id place skills <<<"$card"
    case " $skills " in
      *" sdlc-review "*) play "work kanban task $id, which is in review: you are its reviewer" "$place" $skills ;;
      *) play "work kanban task $id" "$place" $skills ;;
    esac || return
    [ "$(board show "$id" --json | jq -r .task.status)" != running ] || return 126
  }

  "${env[@]}" timeout 2700 hermes gateway run -q --listen "127.0.0.1:$port" </dev/null >"$tmp/log/gateway.txt" 2>&1 &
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
      message=$(sed "s|@WORK@|$tmp/work|g" "$dir/$name/prompt.md")
      if [ -n "$claude" ]; then
        play "$message" ""
      else
        "${env[@]}" timeout 800 hermes chat --oneshot --format stream-json --max-turns 40 --source tool --in "$tmp/work" \
          -q "$message" </dev/null >"$tmp/log/run.jsonl" 2>"$tmp/log/run.err"
      fi
      rc=$?
    else
      rc=124
      SECONDS=0
      for i in $(seq 160); do
        # A round is a few seconds for Hermes, whose worker runs beside this loop, and a whole turn for Claude Code.
        [ -z "$claude" ] || [ "$SECONDS" -lt 1800 ] || break
        # A card for another profile would start a worker in the user's own Hermes.
        board list --json 2>/dev/null | jq -e --arg profile "${home##*/}" '
          any(.[]; .assignee != $profile and .assignee != "user" and (.status | IN("triage", "blocked", "done", "archived") | not))' >/dev/null && rc=125 && break
        dispatch >>"$tmp/log/dispatch.txt" 2>&1 || { rc=$?; break; }
        board list --json 2>/dev/null |
          jq -e 'any(.[]; .status == "running" or .status == "ready" or (.status == "review" and .assignee != "user")) | not' >/dev/null && rc=0 && break
        sleep 8
      done
      cp "$tmp"/board/kanban/boards/software-factory/logs/* "$tmp/log/" 2>/dev/null
    fi
    board list --json 2>/dev/null | jq -r '.[].id' | while IFS= read -r i; do board show "$i" --json; done | jq -s . >"$tmp/log/cards.json"
    if [ "$rc" -eq 125 ]; then
      reason="fail: the worker left an open card for someone else"
    elif [ "$rc" -eq 126 ]; then
      reason="fail: the worker ended and left its card running"
    elif [ "$rc" -ne 0 ]; then
      reason="error: the operator ended with $rc"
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
