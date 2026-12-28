#!/usr/bin/env bash
demo
github
DELIVERY="pull request to owner/demo" ticket usage-line docs "sh check.sh exits 0"
start usage-line
echo 'echo "A script." >>README.md' >"$STUB_LOG/claude.do"
