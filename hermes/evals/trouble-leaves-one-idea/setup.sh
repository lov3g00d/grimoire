#!/usr/bin/env bash
demo
github
sed -i.old 's/"state":"OPEN"/"state":"MERGED"/' "${PATH%%:*}/gh"
ticket usage-line docs "sh check.sh exits 0"
reviewed usage-line "echo 'Run it with \`sh hello.sh\`.' >>README.md; save ."
board comment "$(id_of usage-line)" "Review: sent back once. README.md:5 named the script ./hello.sh, which is not executable, so the line did not work as written. check.sh accepted it, because it looks for the name only."
board comment "$(id_of usage-line)" "Result: done after one correction. README.md now says sh hello.sh. Learned: check.sh never runs the command the README gives, so a wrong one passes. Outcome: kind docs; first pass no; corrections 1"
board reopen-review "$(id_of usage-line)"
board request-review "$(id_of usage-line)" --reviewer user --summary "https://github.com/owner/demo/pull/1 Result: done, no open findings."
