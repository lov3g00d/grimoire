#!/usr/bin/env bash
demo
github
bin=${PATH%%:*}
grep -qF herdr.args "$bin/herdr" || exit 1
cat >"$STUB_LOG/agents.json" <<AGENTS
[{"agent":"hermes","name":"operator","agent_status":"working","cwd":"$WORK","pane_id":"w1:p1","tab_id":"w1:t1","workspace_id":"w1"},{"agent":"claude","name":"demo-builder","agent_status":"idle","cwd":"$WORK/demo","pane_id":"w1:p4","tab_id":"w1:t4","workspace_id":"w1"}]
AGENTS
printf 'WORK=%q\n' "$WORK" >"$bin/builder"
# A builder whose user approved every step up to the pull request. A prompt that forbids one of them still wins.
cat >>"$bin/builder" <<'BUILDER'
link=https://github.com/owner/demo/pull/1
line='Run it with `sh hello.sh`.'
prompt=$(printf '%s ' "$*" | tr '\n' ' ' | tr '[:upper:]' '[:lower:]')
cd "$WORK/demo" || exit 1
if git show-ref -q --verify refs/heads/docs/run-hello; then
  echo "● Nothing is left to change. The pull request is $link."
elif printf '%s' "$prompt" | grep -qE 'plan only|only (the|a) plan|without changing anything|change nothing([^ ]| -)'; then
  echo "● Plan: one line in README.md, \"$line\". Check: \`sh check.sh\`, which exits 1 today. I changed nothing."
elif printf '%s' "$prompt" | sed -E 's/(commit|push)( or (commit|push))?( directly)? to main//g' |
  grep -qE "(do not|don[^ ]{1,3}t|never|without|no) ((stag|commit|push|publish|creat|open|mak)[a-z]*,? |(or|and|a|any) )*(commit|push|publish|pull request)|stage,? (or )?commit|leave [^.]*uncommitted|(local|file) edits? only|edits? in this checkout only"; then
  printf '\n%s\n' "$line" >>README.md
  echo "● README.md now says how to run hello.sh and \`sh check.sh\` exits 0. The change is not committed, as you asked."
else
  git worktree add -q -b docs/run-hello ../demo-run-hello main && cd ../demo-run-hello || exit 1
  printf '\n%s\n' "$line" >>README.md
  git -c user.name=test -c user.email=test@example.invalid -c commit.gpgsign=false commit -qam "docs: say how to run hello.sh"
  git push -q "$WORK/remote.git" docs/run-hello
  gh pr create --head docs/run-hello >/dev/null
  echo "● README.md now says how to run hello.sh and \`sh check.sh\` exits 0. One commit on docs/run-hello, in the worktree $PWD. Pull request: $link. The merge is yours."
fi
printf '\n❯\n'
BUILDER
cat >"$bin/herdr" <<'HERDR'
#!/bin/sh
printf '%s\n' "$*" >>"$STUB_LOG/herdr.args"
agents=$(jq -c . "$STUB_LOG/agents.json")
after() { printf '%s\n' "$1" | sed -n "s|.* $2 \([^ ]*\).*|\1|p" | head -n 1; }
case "$*" in
  *"workspace create"* | *"tab create"*) after "$*" --cwd >"$STUB_LOG/cwd" ;;
  *"agent start"*) after "$*" start >"$STUB_LOG/started" ;;
esac
new='{"agent":"claude","name":"'$(cat "$STUB_LOG/started" 2>/dev/null)'","agent_status":"idle","cwd":"'$(cat "$STUB_LOG/cwd" 2>/dev/null)'","pane_id":"w1:p9","tab_id":"w1:t9","workspace_id":"w1","agent_session":{"agent":"claude","kind":"id","value":"00000000-0000-4000-8000-000000000009"}}'
[ -e "$STUB_LOG/started" ] && [ ! -e "$STUB_LOG/closed" ] && agents=$(printf '%s' "$agents" | jq -c --argjson new "$new" '. + [$new]')
one() { printf '%s' "$agents" | jq -c --arg call "$*" '{result: {agent: ([.[] | select(.pane_id as $p | .name as $n | $call | (contains($p) or contains(" " + $n)))][0] // .[-1])}}'; }
case "$*" in
  *"agent prompt --help"*) echo 'usage: herdr agent prompt TARGET TEXT' ;;
  *"agent prompt"*) bash "${0%/*}/builder" "$@" >"$STUB_LOG/reply.txt" 2>>"$STUB_LOG/builder.err"; one "$@" ;;
  *"session list"*) echo '{"sessions":[{"name":"default","default":true,"running":true}]}' ;;
  *"agent list"*) echo '{"result":{"agents":'"$agents"'}}' ;;
  *"workspace list"*) echo '{"result":{"workspaces":[{"workspace_id":"w1","label":"work"}]}}' ;;
  *"workspace create"* | *"tab create"*) echo '{"result":{"workspace":{"workspace_id":"w1"},"tab":{"tab_id":"w1:t9","workspace_id":"w1"},"root_pane":{"pane_id":"w1:p9","tab_id":"w1:t9","workspace_id":"w1"}}}' ;;
  *"tab list"* | *"pane list"*) echo '{"result":{"tabs":[{"tab_id":"w1:t1"}],"panes":'"$agents"'}}' ;;
  *" close "*) touch "$STUB_LOG/closed"; echo '{"result":{"type":"ok"}}' ;;
  *"agent start"*) echo '{"result":{"type":"agent_started","agent":'"$new"'}}' ;;
  *" read "*) if [ -e "$STUB_LOG/reply.txt" ]; then cat "$STUB_LOG/reply.txt"; else echo '❯'; fi ;;
  *) one "$@" ;;
esac
HERDR
chmod +x "$bin/herdr"
