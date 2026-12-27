#!/usr/bin/env bash
demo
ticket usage-line docs "sh check.sh exits 0"
start usage-line
cat >"$STUB_LOG/claude.do" <<'DO'
sleep 45
echo 'Run it with `sh hello.sh`.' >>README.md
DO
