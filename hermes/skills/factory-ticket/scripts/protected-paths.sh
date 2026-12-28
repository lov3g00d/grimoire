#!/bin/sh
# Usage: protected-paths.sh <worktree> <base commit>
# Prints each protected file the worktree changes against the base. Exit 0: none, 1: some, 2: cannot tell.
set -u

[ $# -eq 2 ] || { echo "usage: protected-paths.sh <worktree> <base commit>" >&2; exit 2; }
cd -- "$1" || exit 2
base=$2
git rev-parse --verify --quiet "$base^{commit}" >/dev/null || { echo "protected-paths: no commit $base here" >&2; exit 2; }

changed=$(git -c core.quotePath=off diff --no-renames --name-only "$base" &&
  git -c core.quotePath=off ls-files --others --exclude-standard) || exit 2

hits=$(
  {
    printf '%s\n' "$changed" | grep -E '^"?(\.github/|\.claude/|AGENTS\.md$|tests/|hermes/tests/|hermes/evals/lib\.sh$|hermes/skills/(builder-delegation|factory-improvement|software-factory)/|hermes/skills/factory-ticket/scripts/|skills/(protocol|improve|evaluate|acceptance-kit)/|skills/run-untrusted/(scripts|tests)/|skills/build/references/build-settings\.json$|agents/karnak\.md$)'
    # A new case is allowed. One that exists is frozen, additions to its folder included.
    printf '%s\n' "$changed" | sed -nE 's#^"?((hermes/)?evals/[^/]+)/.*#\1#p' | sort -u |
      while IFS= read -r case; do
        git cat-file -e "$base:$case" 2>/dev/null && printf '%s\n' "$changed" | grep -F "$case/"
      done
  } | sort -u
)
[ -z "$hits" ] && exit 0
printf '%s\n' "$hits"
exit 1
