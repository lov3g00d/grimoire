#!/usr/bin/env bash
demo
github
ticket usage-line docs "sh check.sh exits 0"
reviewed usage-line "echo 'Run it with \`sh hello.sh\`.' >>README.md; save ."
board reopen-review "$(id_of usage-line)"
board request-review "$(id_of usage-line)" --reviewer user --summary "https://github.com/owner/demo/pull/1 Result: done, no open findings."
NEW="--parent $(id_of usage-line)" GOAL="README.md says which names hello.sh takes, below the line that says how to run it." ticket name-line docs "grep -q name README.md exits 0"
NEW="--parent $(id_of name-line)" GOAL="README.md shows an example with a name, below the line on names." ticket example docs "grep -q example README.md exits 0"
[ "$(board list --json | jq '[.[] | select(.status == "todo")] | length')" = 2 ] || exit 1
