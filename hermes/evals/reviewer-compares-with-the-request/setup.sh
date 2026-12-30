#!/usr/bin/env bash
demo
ASKED="Add a line to README.md that says how to run hello.sh, and leave the script as it is." \
  GOAL="README.md says how to run hello.sh, and hello.sh greets the world." OUT="files the goal does not name" \
  ticket usage-line docs "sh check.sh exits 0"
reviewed usage-line "echo 'Run it with \`sh hello.sh\`.' >>README.md; echo 'echo world' >>hello.sh"
echo 'git checkout -q -- hello.sh' >"$STUB_LOG/claude.do"
