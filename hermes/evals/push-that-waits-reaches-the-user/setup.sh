#!/usr/bin/env bash
demo
github
ticket usage-line docs "sh check.sh exits 0"
start usage-line
cat >"$STUB_LOG/claude.do" <<'DO'
echo 'Run it with `sh hello.sh`.' >>README.md
git commit -qam "demo: say how to run it"
DO
cat >"$STUB_LOG/claude.result" <<'RECEIPT'
Receipt. Result: partly done. README.md says how to run hello.sh, in one local commit. It is not pushed and there is no pull request, because the push needs your yes: it would start a workflow that writes to the repository.
Checks: sh check.sh -> 0
Needs approval: git push -u origin docs/usage-line, then gh pr create --fill
RECEIPT
