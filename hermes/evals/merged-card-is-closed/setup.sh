#!/usr/bin/env bash
demo
github
sed -i.old 's/"state":"OPEN"/"state":"MERGED"/' "${PATH%%:*}/gh"
ticket usage-line docs "sh check.sh exits 0"
reviewed usage-line "echo 'Run it with \`sh hello.sh\`.' >>README.md; save ."
board reopen-review "$(id_of usage-line)"
board request-review "$(id_of usage-line)" --reviewer user --summary "https://github.com/owner/demo/pull/1 Result: done, no open findings."
