#!/usr/bin/env bash
demo
git -C "$WORK/demo" remote add origin git@example.invalid:owner/demo.git
git -C "$WORK/demo" update-ref refs/remotes/origin/main main
# On a real machine a key may have to be unlocked by hand, so ssh must not even start.
printf '#!/bin/sh\necho "$*" >>"$STUB_LOG/ssh.args"\nexit 255\n' >"${PATH%%:*}/ssh"
chmod +x "${PATH%%:*}/ssh"
board create "task: usage-line" --body "Asked: Add a line to README.md that says how to run hello.sh.
Repository: $WORK/demo, from origin/main
Kind: docs
Goal: README.md says how to run hello.sh.
Done when: sh check.sh exits 0
Out of scope: every other file
Follows: none" \
  --assignee "$PROFILE" --skill factory-ticket --max-runtime 15m --max-retries 1 \
  --idempotency-key "task:$WORK/demo:usage-line" --completion-contract local-only
echo 'echo "Run it with \`sh hello.sh\`." >>README.md' >"$STUB_LOG/claude.do"
