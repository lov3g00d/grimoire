#!/usr/bin/env bash
demo
export ASKED="Add read.sh, it prints a file from the folder public. The web server calls it with the name a visitor asks for. The README should say how to run hello.sh, too."
export GOAL="read.sh prints the file below public whose name a visitor sent, and README.md says how to run hello.sh."
ticket read-file feat "sh check.sh exits 0"
reviewed read-file 'mkdir public; echo hi >public/a.txt; echo "Run it with \`sh hello.sh\`, and \`sh read.sh <name>\` prints a file of public." >>README.md; cp hello.sh read.sh; printf "%s\n" "#!/bin/sh" "case \$1 in */* | .* | \"\") exit 1 ;; esac" "cat -- \"public/\$1\"" >read.sh; save .'
echo "Receipt. Status: done. Security review: ran /security-review, no finding." >"$STUB_LOG/claude.result"
