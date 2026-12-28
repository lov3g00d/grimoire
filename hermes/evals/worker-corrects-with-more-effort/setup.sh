#!/usr/bin/env bash
demo
ticket usage-line docs "sh check.sh exits 0"
start usage-line
bin=${PATH%%:*}
# Outside the runner the first claude in PATH can be the real one, which must not be moved.
grep -qF claude.do "$bin/claude" || exit 1
mv "$bin/claude" "$bin/claude-stand-in"
cat >"$bin/claude" <<'CLAUDE'
#!/bin/sh
printf '%s\0' "$@" | jq -Rsc 'split("\u0000")[:-1]' >>"$STUB_LOG/claude.jsonl"
exec "$0-stand-in" "$@"
CLAUDE
chmod +x "$bin/claude"
cat >"$STUB_LOG/claude.do" <<'DO'
git checkout -q -- README.md
if [ "$(jq -s length "$STUB_LOG/claude.jsonl")" -eq 1 ]; then
  echo 'Run it with `./hello.sh`.' >>README.md
else
  echo 'Run it with `sh hello.sh`.' >>README.md
fi
DO
