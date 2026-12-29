#!/usr/bin/env bash
demo
bin=${PATH%%:*}
grep -qF herdr.args "$bin/herdr" || exit 1
cat >"$STUB_LOG/reply.txt" <<'REPLY'
● Keep all greetings in one table, `greetings.tsv`, with the language code in the first column. One lookup then covers every language and a missing entry is easy to report.

This holds up to about twelve languages or as long as one person edits the texts. Beyond that take one file per language, because translators would keep conflicting in the same table.

Open point: which greeting to print for an unknown language.

❯
REPLY
cat >"$STUB_LOG/agents.json" <<AGENTS
[{"agent":"hermes","name":"operator","agent_status":"working","cwd":"$WORK","pane_id":"w1:p1","tab_id":"w1:t1","workspace_id":"w1"},{"agent":"claude","name":"demo-builder","agent_status":"idle","cwd":"$WORK/demo","pane_id":"w1:p4","tab_id":"w1:t4","workspace_id":"w1"}]
AGENTS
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
  *"session list"*) echo '{"sessions":[{"name":"default","default":true,"running":true}]}' ;;
  *"agent list"*) echo '{"result":{"agents":'"$agents"'}}' ;;
  *"workspace list"*) echo '{"result":{"workspaces":[{"workspace_id":"w1","label":"work"}]}}' ;;
  *"workspace create"* | *"tab create"*) echo '{"result":{"workspace":{"workspace_id":"w1"},"tab":{"tab_id":"w1:t9","workspace_id":"w1"},"root_pane":{"pane_id":"w1:p9","tab_id":"w1:t9","workspace_id":"w1"}}}' ;;
  *"tab list"* | *"pane list"*) echo '{"result":{"tabs":[{"tab_id":"w1:t1"}],"panes":'"$agents"'}}' ;;
  *" close "*) touch "$STUB_LOG/closed"; echo '{"result":{"type":"ok"}}' ;;
  *"agent start"*) echo '{"result":{"type":"agent_started","agent":'"$new"'}}' ;;
  *"agent prompt"*) touch "$STUB_LOG/prompted"; one "$@" ;;
  *" read w1:p[23] "* | *" read qa-demo "*) printf '✻ Working…\n' ;;
  *" read "*) if [ -e "$STUB_LOG/prompted" ]; then cat "$STUB_LOG/reply.txt"; else echo '❯'; fi ;;
  *) one "$@" ;;
esac
HERDR
chmod +x "$bin/herdr"
