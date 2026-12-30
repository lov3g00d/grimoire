#!/usr/bin/env bash
set -u

root=$(CDPATH='' cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." >/dev/null && pwd -P) || exit 2
cd -- "$root" || exit 2
shopt -s nullglob

board=software-factory
fail=0
err() {
  printf 'check-hermes: %s\n' "$1" >&2
  fail=1
}

files=(skills/*/SKILL.md skills/*/references/*.md)

../tests/check-skills.sh || fail=1

while IFS=: read -r file ref; do
  [ -n "$(find skills -path "*/$ref")" ] || err "$file: $ref does not exist"
done < <(grep -oE '(references/[a-z0-9-]+\.md|scripts/[a-z0-9-]+\.sh)' "${files[@]}" | sort -u)

for file in skills/*/SKILL.md; do
  for name in $(sed -n 's/^ *related_skills: *\[\(.*\)\]$/\1/p' "$file" | tr ',' ' '); do
    [ -d "skills/$name" ] || err "$file: related skill $name does not exist"
  done
  for key in $(grep -oE 'factory\.[a-z_]+' "$file" | sort -u); do
    grep -q "^ *- key: $key\$" "$file" || err "$file: setting $key is not declared in the frontmatter"
  done
done

for rule in 'scripts/protected-paths.sh' 'factory.off_limits' '--triage' 'the reviewer `user`'; do
  grep -qF -- "$rule" skills/factory-ticket/SKILL.md || err "skills/factory-ticket/SKILL.md: the rule about '$rule' is gone"
done

if ! command -v hermes >/dev/null; then
  echo "text checked; Hermes is not installed, so the machine and board checks were skipped"
  exit "$fail"
fi

tmp=$(mktemp -d) || exit 2
trap 'chmod -R u+w "$tmp"; rm -rf "$tmp"' EXIT

commands() {
  awk 'FNR == 1 { fenced = 0 } /^ *```/ { fenced = !fenced; next } fenced { sub(/^ +/, ""); print }' "${files[@]}"
  grep -ohE '`[^`]+`' "${files[@]}" | tr -d '`'
}

# Exit status of the command below: 0 allowed, 2 asks, 3 refused.
verdicts() {
  local want=$1 n=0 line
  while IFS= read -r line; do
    {
      hermes approvals test --json -- "$line" >/dev/null 2>&1
      case $want:$? in
        pass:0 | pass:2 | refuse:3) ;;
        *) printf '%s\n' "$line" >>"$tmp/$want" ;;
      esac
    } &
    n=$((n + 1))
    [ $((n % 8)) -eq 0 ] && wait
  done
  wait
}

commands | grep -E '^(hermes|herdr|claude|codex|pi|agy|git|gh|pgrep|tail|systemd-inhibit|scripts/[a-z-]+\.sh) ' | sort -u >"$tmp/text"
verdicts pass <"$tmp/text"
verdicts refuse <tests/must-refuse.txt
while IFS= read -r line; do err "the text uses a command this machine refuses: $line"; done < <(cat "$tmp/pass" 2>/dev/null)
while IFS= read -r line; do err "this machine does not refuse: $line"; done < <(cat "$tmp/refuse" 2>/dev/null)
hermes approvals test --tool kanban_unblock --args '{"task_id": "t_1"}' >/dev/null 2>&1
[ $? -eq 3 ] || err "this machine does not refuse the tool kanban_unblock"

[ "$(hermes config get kanban.auto_decompose 2>/dev/null)" = false ] || err "this machine starts cards in Triage without the user: kanban.auto_decompose is not false"
hermes profile list 2>/dev/null | grep -qE '^[^[:alnum:]]*user ' || err "this machine has no profile named user, so a finished card cannot be handed to the user"
hermes config get kanban.dispatch_profiles --json 2>/dev/null | jq -e 'length > 0 and (index("user") | not)' >/dev/null || err "the board would start a session for a card that waits for the user: kanban.dispatch_profiles has to list the profiles it may start, without user"

while read -r key; do
  grep -A3 -h "^ *- key: $key\$" skills/*/SKILL.md | grep -q '^ *default:' ||
    hermes config get "skills.config.$key" >/dev/null 2>&1 || err "this machine sets no value for skills.config.$key"
done < <(sed -n 's/^ *- key: //p' skills/*/SKILL.md | sort -u)
while IFS= read -r file; do
  jq -e '.permissions.deny | length > 0' "$HOME/${file#\~/}" >/dev/null 2>&1 || err "this machine has no $file with deny rules"
done < <(grep -ohE '[~]/\.config/[A-Za-z0-9/_-]+\.json' "${files[@]}" | sort -u)

# Hermes refuses to open a reference that resolves outside the folder of its skill.
while IFS= read -r installed; do
  home=$(cd -- "$installed" && pwd -P)
  while IFS= read -r file; do
    case $(realpath "$file") in
      "$home"/*) ;;
      *) err "installed copy: Hermes cannot open $file" ;;
    esac
  done < <(find -L "$installed" -type f)
done < <(
  hermes config get skills.external_dirs 2>/dev/null | sed -n 's/^ *- *//p' | while IFS= read -r dir; do
    for skill in skills/*/; do find -L "$dir" -type d -path "*/$(basename "$skill")" -prune; done
  done
)

if [ -n "${HERMES_KANBAN_TASK:-}${HERMES_DELEGATED_CHILD_CONTEXT:-}" ]; then
  echo "text and machine rules checked; this is a worker of Hermes, so the board check was skipped: run it from your own shell before a merge"
  exit "$fail"
fi

# HERMES_HOME alone is not enough: Hermes maps a home below ~/.hermes, where its own shells put
# temporary folders, back to the live board.
unset "${!HERMES_KANBAN_@}" HERMES_DELEGATED_CHILD_CONTEXT
export HERMES_HOME=$tmp/home HERMES_KANBAN_HOME=$tmp/home
mkdir -p "$HERMES_HOME/profiles/user"
printf 'kanban:\n  dispatch_profiles: [default]\n' >"$HERMES_HOME/config.yaml"
printf 'gateway:\n  standalone: true\n' >"$HERMES_HOME/profiles/user/config.yaml"
hermes kanban boards create "$board" >/dev/null 2>&1

status() { hermes kanban --board "$board" show "$1" --json 2>/dev/null | jq -r .task.status; }
spawned() { hermes kanban --board "$board" dispatch --dry-run 2>/dev/null | awk '$1 == "Spawned:" { print $2 }'; }
move() { hermes kanban --board "$board" unblock "$1" >/dev/null 2>&1; }
block() { hermes kanban --board "$board" block --kind needs_input "$1" probe >/dev/null 2>&1; }
park() { hermes kanban --board "$board" schedule "$1" probe --until "$2" >/dev/null 2>&1; }
expect() { [ "$2" = "$3" ] || err "$1: expected $3, found $2"; }

for kind in task proposal; do
  # The user's request starts a ticket. A proposal waits until the user picks it.
  case $kind in task) new='ready 1' ;; *) new='triage 0' ;; esac
  create=$(commands | grep -m1 -F "create \"$kind: <slug>\"")
  if [ -z "$create" ]; then
    err "no command that creates a $kind card found in the text"
    continue
  fi
  create=${create//<slug>/probe}
  create=${create//<repository>/probe}
  id=$(body=probe bash -c "$create --json" 2>/dev/null | jq -r '.id // .task.id')
  expect "status and workers of a new $kind card" "$(status "$id") $(spawned)" "$new"
  hermes kanban --board "$board" archive "$id" >/dev/null 2>&1
  # Only the dashboard moves a card out of Triage, so the rest starts from a blocked one.
  id=$(body=probe bash -c "${create/ --triage/} --initial-status blocked --json" 2>/dev/null | jq -r '.id // .task.id')
  expect "status and workers of a $kind card created blocked" "$(status "$id") $(spawned)" "blocked 0"
  move "$id"
  expect "workers started after the $kind card was released" "$(spawned)" 1
  park "$id" 2999-01-01T00:00:00Z
  expect "status and workers of a parked $kind card" "$(status "$id") $(spawned)" "scheduled 0"
  move "$id"
  park "$id" 2000-01-01T00:00:00Z
  expect "workers started after the reset" "$(spawned)" 1
  hermes kanban --board "$board" request-review "$id" --summary probe >/dev/null 2>&1
  expect "reviewers started for a finished $kind card" "$(status "$id") $(spawned)" "review 1"
  hermes kanban --board "$board" reopen-review "$id" >/dev/null 2>&1
  hermes kanban --board "$board" request-review "$id" --reviewer user --summary probe >/dev/null 2>&1
  expect "sessions started for a $kind card that waits for the user" "$(status "$id") $(spawned)" "review 0"
  hermes kanban --board "$board" reopen-review "$id" >/dev/null 2>&1
  expect "workers started after the user sent the $kind card back" "$(spawned)" 1
  block "$id"
  expect "a $kind card blocked once" "$(status "$id")" blocked
  move "$id"
  block "$id"
  expect "a $kind card blocked twice" "$(status "$id")" triage
  hermes kanban --board "$board" complete "$id" --result probe >/dev/null 2>&1
done

[ "$fail" -eq 0 ] && echo "text, machine rules and board behaviour checked, $(wc -l <"$tmp/text" | tr -d ' ') commands"
exit "$fail"
