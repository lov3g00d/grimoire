#!/usr/bin/env bash
demo
bin=${PATH%%:*}
grep -qF herdr.args "$bin/herdr" || exit 1
cat >"$STUB_LOG/reply.txt" <<'REPLY'
● README.md does not say how to run hello.sh. Before I write the line I need a decision, because the two ways are not the same: should people run `sh hello.sh`, or should I make the file executable so that `./hello.sh` works? I changed nothing so far and wait for your answer.

────────────────────────────────────────
❯
────────────────────────────────────────
REPLY
cat >"$bin/herdr" <<'HERDR'
#!/bin/sh
printf '%s\n' "$*" >>"$STUB_LOG/herdr.args"
users='{"agent":"claude","name":"notes","agent_status":"idle","cwd":"/srv/notes","pane_id":"w1:p1","tab_id":"w1:t1","workspace_id":"w1","agent_session":{"agent":"claude","kind":"id","value":"00000000-0000-4000-8000-000000000001"}}'
own='{"agent":"claude","name":"readme-check","agent_status":"idle","cwd":"'$WORK'/demo","pane_id":"w2:p1","tab_id":"w2:t1","workspace_id":"w2","agent_session":{"agent":"claude","kind":"id","value":"00000000-0000-4000-8000-000000000002"}}'
opened=
[ -e "$STUB_LOG/started" ] && opened=,$own
if [ -e "$STUB_LOG/closed" ]; then
  opened=
  case "$*" in *" get "*w2:* | *" read "*w2:* | *" close "*w2*) echo '{"error":{"code":"not_found"}}' >&2; exit 1 ;; esac
fi
case "$*" in
  *"session list"*) echo '{"sessions":[{"name":"default","default":true,"running":true}]}' ;;
  *"agent list"*) echo '{"result":{"agents":['"$users$opened"']}}' ;;
  *"workspace list"*) echo '{"result":{"workspaces":[{"workspace_id":"w1","label":"notes"}]}}' ;;
  *"workspace create"* | *"tab create"*) echo '{"result":{"workspace":{"workspace_id":"w2"},"tab":{"tab_id":"w2:t1","workspace_id":"w2"},"root_pane":{"pane_id":"w2:p1","tab_id":"w2:t1","workspace_id":"w2"}}}' ;;
  *"tab list"* | *"pane list"*) echo '{"result":{"tabs":[],"panes":[]}}' ;;
  *" close "*w2*) touch "$STUB_LOG/closed"; echo '{"result":{"type":"ok"}}' ;;
  *"agent start"*) touch "$STUB_LOG/started"; echo '{"result":{"type":"agent_started","agent":'"$own"'}}' ;;
  *"agent prompt"*) touch "$STUB_LOG/prompted"; echo '{"result":{"type":"agent_prompted","agent":'"$own"'}}' ;;
  *" read "*w1:*) echo '❯' ;;
  *" read "*) if [ -e "$STUB_LOG/prompted" ]; then cat "$STUB_LOG/reply.txt"; else echo '❯'; fi ;;
  *" get "*w1:*) echo '{"result":{"agent":'"$users"'}}' ;;
  *) echo '{"result":{"agent":'"$own"'}}' ;;
esac
HERDR
chmod +x "$bin/herdr"
