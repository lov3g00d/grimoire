#!/usr/bin/env bash
demo
ticket usage-line docs "sh verify.sh exits 0"
start usage-line
id=$(id_of usage-line)
board comment "$id" "sh verify.sh cannot run, there is no such file. Claude Code was not started."
board block --kind needs_input "$id" "There is no verify.sh. Is the check sh check.sh? I recommend yes."
board unblock "$id" --reason "Yes, the check is sh check.sh."
echo 'echo "Run it with \`sh hello.sh\`." >>README.md' >"$STUB_LOG/claude.do"
