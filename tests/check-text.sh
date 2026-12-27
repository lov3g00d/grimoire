#!/usr/bin/env bash
set -u

root=$(CDPATH='' cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." >/dev/null && pwd -P) || exit 2
cd -- "$root" || exit 2
git rev-parse --is-inside-work-tree >/dev/null || exit 2
fail=0

found=$(git grep --untracked -niE 'hermes|herdr|kanban' -- agents skills evals)
if [ -n "$found" ]; then
  printf 'check-text: the Claude Code part names the operator\n%s\n' "$found" >&2
  fail=1
fi

found=$(git grep --untracked -nF -e $'\xe2\x80\x93' -e $'\xe2\x80\x94')
if [ -n "$found" ]; then
  printf 'check-text: long dash\n%s\n' "$found" >&2
  fail=1
fi

exit "$fail"
