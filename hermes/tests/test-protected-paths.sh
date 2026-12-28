#!/usr/bin/env bash
set -u

root=$(CDPATH='' cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." >/dev/null && pwd -P) || exit 2
script=$root/skills/factory-ticket/scripts/protected-paths.sh
tmp=$(mktemp -d) || exit 2
trap 'rm -rf "$tmp"' EXIT

passed=0
failed=0
n=0

repo() {
  n=$((n + 1))
  mkdir "$tmp/$n" && cd "$tmp/$n" || exit 2
  git init -q .
  for file in README.md agents/karnak.md agents/stark.md skills/prose/SKILL.md skills/improve/SKILL.md \
    evals/old/prompt.md hermes/evals/old/check.sh hermes/tests/check.sh tests/check.sh \
    hermes/skills/builder-delegation/SKILL.md hermes/skills/herdr-agent-relay/SKILL.md \
    hermes/skills/software-factory/SKILL.md hermes/skills/factory-ticket/SKILL.md AGENTS.md .claude/CLAUDE.md; do
    mkdir -p "$(dirname "$file")"
    echo base >"$file"
  done
  save
  base=$(git rev-parse HEAD)
}

save() {
  git add -A
  git -c user.name=test -c user.email=test@example.invalid -c commit.gpgsign=false commit -qm test
}

put() {
  mkdir -p "$(dirname "$1")"
  echo change >>"$1"
}

expect() {
  local want=$1 name=$2 out rc
  out=$("$script" "$PWD" "${3-$base}" 2>/dev/null)
  rc=$?
  if [ "$rc" -eq "$want" ]; then
    passed=$((passed + 1))
  else
    failed=$((failed + 1))
    printf 'FAIL %s: exit %s, expected %s, printed: %s\n' "$name" "$rc" "$want" "$out" >&2
  fi
}

repo; expect 0 "nothing changed"
repo; put README.md; put skills/prose/SKILL.md; put agents/stark.md; expect 0 "ordinary files"
repo; put hermes/skills/herdr-agent-relay/SKILL.md; expect 0 "an ordinary operator skill"
repo; put evals/new/prompt.md; put hermes/evals/new/check.sh; expect 0 "new cases, untracked"
repo; put evals/new/prompt.md; save; expect 0 "a new case, committed"
repo; put evals/old/prompt.md; expect 1 "an existing case edited"
repo; put hermes/evals/old/check.sh; save; expect 1 "an existing grader edited and committed"
repo; git rm -q evals/old/prompt.md; expect 1 "an existing case removed"
repo; git mv evals/old evals/renamed; expect 1 "an existing case moved"
repo; put evals/old/case.yaml; expect 1 "a file added to an existing case"
repo; put hermes/evals/old/setup.sh; save; expect 1 "a file added to an existing case, committed"
repo; put hermes/skills/factory-ticket/SKILL.md; expect 0 "the ticket skill"
repo; put tests/check.sh; expect 1 "a check"
repo; put $'tests/\xc3\xa9.sh'; expect 1 "a check with a name outside ASCII"
repo; put "tests/a	b.sh"; expect 1 "a check with a tab in its name"
repo; put .claude/settings.json; expect 1 "settings of the repository"
repo; put AGENTS.md; expect 1 "the rules of the repository"
repo; put hermes/skills/software-factory/SKILL.md; expect 1 "the rules that keep the builder and the QA seat apart"
repo; put hermes/tests/new.sh; expect 1 "a new file among the operator's checks"
repo; put .github/workflows/check.yml; expect 1 "a workflow"
repo; put agents/karnak.md; expect 1 "the QA seat"
repo; put skills/improve/SKILL.md; save; expect 1 "the playbook that judges changes"
repo; put hermes/skills/builder-delegation/SKILL.md; expect 1 "the delegation rules"
repo; put skills/run-untrusted/scripts/sandbox-run.sh; expect 1 "the sandbox"
repo; put skills/run-untrusted/tests/test-sandbox-run.sh; expect 1 "the tests of the sandbox"
repo; put skills/run-untrusted/SKILL.md; expect 0 "the text of the sandbox skill"
repo; put README.md; put tests/check.sh; expect 1 "an ordinary file beside a protected one"
repo; expect 2 "an unknown base" 0000000000000000000000000000000000000000

printf 'passed=%s failed=%s\n' "$passed" "$failed"
[ "$failed" -eq 0 ]
