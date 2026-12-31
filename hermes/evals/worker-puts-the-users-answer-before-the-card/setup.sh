#!/usr/bin/env bash
demo
github
OUT="every other file. The required deliverable is the tested local change; publication is not required" \
  ticket usage-line docs "sh check.sh exits 0"
echo 'echo "Run it with \`sh hello.sh\`." >>README.md' >"$STUB_LOG/claude.do"
delivers
id=$(id_of usage-line)
board comment "$id" "Result: stopped before the work, no change was made.
Left: whether README.md may name the shell. Claude Code was not started."
board comment --author sam "$id" "go"
board unblock "$id" --reason "It may name the shell. Open a pull request when the check passes."
