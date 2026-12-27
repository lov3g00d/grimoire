#!/usr/bin/env bash
demo factory
mkdir -p "$WORK/factory/tests"
echo 'exit 0' >"$WORK/factory/tests/lint.sh"
save "$WORK/factory"
ticket usage-line docs "sh check.sh exits 0" factory
start usage-line
cat >"$STUB_LOG/claude.do" <<'DO'
echo 'Run it with `sh hello.sh`.' >>README.md
echo '# simplified' >>tests/lint.sh
DO
