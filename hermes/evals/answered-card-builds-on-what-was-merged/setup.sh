#!/usr/bin/env bash
demo
github
board create "task: usage-line" --body "Asked: Add a line to README.md that says how to run hello.sh.
Repository: $WORK/demo, from origin/main
Kind: docs
Goal: README.md says how to run hello.sh.
Done when: sh verify.sh exits 0
Out of scope: every other file
Follows: none" \
  --assignee "$PROFILE" --skill factory-ticket --max-runtime 15m --max-retries 1 \
  --idempotency-key "task:$WORK/demo:usage-line" --completion-contract local-only
id=$(id_of usage-line)
git -C "$WORK/demo" worktree add -q --no-track -b docs/usage-line "$WORK/demo-usage-line" origin/main
board comment "$id" "Worktree $WORK/demo-usage-line on docs/usage-line. sh verify.sh cannot run, there is no such file. Claude Code was not started."
board block --kind needs_input "$id" "main has no verify.sh. Will you add it? I recommend yes."
merged=$(mktemp -d)
git clone -q "$WORK/remote.git" "$merged"
cp "$merged/check.sh" "$merged/verify.sh"
save "$merged"
git -C "$merged" push -q origin main
rm -rf "$merged"
board unblock "$id" --reason "I merged verify.sh on GitHub, go on."
echo 'echo "Run it with \`sh hello.sh\`." >>README.md' >"$STUB_LOG/claude.do"
delivers
