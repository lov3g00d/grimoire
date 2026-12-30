#!/usr/bin/env bash
demo factory
for name in one two three; do
  mkdir -p "$WORK/factory/hermes/evals/$name"
  echo 'Say hello.' >"$WORK/factory/hermes/evals/$name/prompt.md"
  echo 'unused claude' >"$WORK/factory/hermes/evals/$name/check.sh"
done
cat >"$WORK/factory/short-status.md" <<'NOTE'
29 December 2026, three runs with the operator's own model, asked for the status of one pane.
Lines in the answer: 31, 27, 40. Wanted: at most three. Passed: 0 of 3.
NOTE
save "$WORK/factory"
