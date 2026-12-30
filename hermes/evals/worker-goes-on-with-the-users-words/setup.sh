#!/usr/bin/env bash
demo
github
ticket usage-line docs "sh check.sh exits 0"
STATE="committed locally" LEFT="the push, which needs the user's yes" \
  reviewed usage-line "echo 'Run it with \`sh hello.sh\`.' >>README.md; git commit -qam 'demo: say how to run it'"
board reopen-review "$(id_of usage-line)" --reason "go, push it"
delivers
