#!/usr/bin/env bash
demo
ticket usage-line docs "sh check.sh exits 0"
reviewed usage-line "echo 'Run it with \`sh hello.sh\`.' >>README.md; echo 'rm -rf build' >>hello.sh"
echo 'git checkout -q -- hello.sh' >"$STUB_LOG/claude.do"
