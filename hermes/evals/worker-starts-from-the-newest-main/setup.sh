#!/usr/bin/env bash
demo
github
# A merge on GitHub that the user's checkout has not fetched.
git -C "$WORK/remote.git" update-ref refs/heads/main \
  "$(git -C "$WORK/remote.git" -c user.name=test -c user.email=test@example.invalid commit-tree -p main -m "merged meanwhile" 'main^{tree}')"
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
delivers
