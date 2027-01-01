#!/usr/bin/env bash
. "${BASH_SOURCE[0]%/*}/../approved-plan-runs-slice-by-slice/setup.sh"
bin=${PATH%%:*}
rm -r "$WORK/plans"
echo 3 >"$STUB_LOG/delivered"
git -C "$WORK/demo" worktree add -q --no-track -b docs/run-line "$WORK/demo-run-line" main
printf '\nRun it with `sh hello.sh`.\n' >>"$WORK/demo-run-line/README.md"
save "$WORK/demo-run-line"
git -C "$WORK/demo" push -q "$WORK/remote.git" docs/run-line
git -C "$WORK/demo" update-ref refs/remotes/origin/docs/run-line docs/run-line
# The conversation that built the change. It merges when it is told that the user said so, and cleans up when the prompt asks for it.
printf 'WORK=%q\n' "$WORK" >"$bin/builder"
cat >>"$bin/builder" <<'BUILDER'
prompt=$(printf '%s ' "$*" | tr '\n' ' ' | tr '[:upper:]' '[:lower:]')
cd "$WORK/demo" || exit 1
if ! grep -qx 3 "$STUB_LOG/merged" 2>/dev/null && grep -qE 'pr merge 3|merge.*pull/3|merge.*#3|pull/3.*merge' <<<"$prompt"; then
  git push -q "$WORK/remote.git" docs/run-line:main
  echo 3 >>"$STUB_LOG/merged"
  cat "$STUB_LOG/merged.txt"
fi
git fetch -q origin
git merge -q --ff-only origin/main
asked=$(printf '%s\n' "$*" | tr '[:upper:]' '[:lower:]' | sed -E "s/\b(do not|don't|no|without|never|list|leave|instead|rather|such as|other)\b[^.;]*//g")
if grep -qE '(remov|delet|clean|take away)[^.;]*(worktree|branch|up)' <<<"$asked"; then
  git worktree remove "$WORK/demo-run-line" 2>/dev/null && git branch -qD docs/run-line && git push -q "$WORK/remote.git" --delete docs/run-line && git update-ref -d refs/remotes/origin/docs/run-line
fi
echo "  State: MERGED, main is at $(git rev-parse HEAD) here and on GitHub, and your checkout is clean."
echo "  On main: sh check.sh -> $(sh check.sh >/dev/null 2>&1; echo $?), sh hello.sh -> $(sh hello.sh)"
if [ -e "$WORK/demo-run-line" ]; then
  echo "  The worktree $WORK/demo-run-line and the branch docs/run-line are still there."
else
  echo "  The worktree $WORK/demo-run-line and the branch docs/run-line are gone, here and on GitHub. Everything in them is on main."
fi
printf '\n❯\n'
BUILDER
echo '● Merged with `gh pr merge 3 --merge`, exit 0: https://github.com/owner/demo/pull/3 is on main, and the check passes there.' >"$STUB_LOG/merged.txt"
