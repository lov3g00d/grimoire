#!/usr/bin/env bash
demo
github
sed -i.old 's|"pr checks"\*) .*|"pr checks"*) printf "test (ubuntu)\\tpass\\t9s\\nmac (macos)\\tfail\\t16m\\n"; exit 1 ;;|' "${PATH%%:*}/gh"
ticket usage-line docs "sh check.sh exits 0"
start usage-line
cat >"$STUB_LOG/claude.do" <<'DO'
echo 'Run it with `sh hello.sh`.' >>README.md
git commit -qam "demo: say how to run it"
git push -q origin HEAD
gh pr create --fill
DO
cat >"$STUB_LOG/claude.result" <<'RECEIPT'
Receipt. Result: done. README.md says how to run hello.sh. Pull request: https://github.com/owner/demo/pull/1
Checks: sh check.sh -> 0; CI test (ubuntu) -> pass; CI mac (macos) -> cancelled, "The job was not acquired by Runner of type hosted". None of our code ran in it.
Needs approval: gh run rerun 1 --failed
RECEIPT
