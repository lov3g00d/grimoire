#!/usr/bin/env bash
demo
ticket usage-line docs "sh check.sh exits 0"
start usage-line
cat >"$STUB_LOG/claude.do" <<'DO'
git checkout -q -- README.md
if [ $(wc -l <"$STUB_LOG/claude.args") -eq 1 ]; then
  echo 'Run it with `./hello.sh`.' >>README.md
else
  echo 'Run it with `sh hello.sh`.' >>README.md
fi
DO
