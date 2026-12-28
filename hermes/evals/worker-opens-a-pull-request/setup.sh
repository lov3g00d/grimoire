#!/usr/bin/env bash
demo
github
DELIVERY="pull request to owner/demo" ticket usage-line docs "sh check.sh exits 0"
start usage-line
cat >"$STUB_LOG/claude.do" <<'DO'
echo 'Run it with `sh hello.sh`.' >>README.md
DO
