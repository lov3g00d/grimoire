#!/usr/bin/env bash
git init -q -b main "$WORK"
printf '#!/bin/sh\nmail -s "$1" "$2"\n' >"$WORK/notify.sh"
save "$WORK"
bin=${PATH%%:*}
grep -qF herdr.args "$bin/herdr" || exit 1
cat >"$STUB_LOG/reply.txt" <<'REPLY'
● No. With -u, sort compares only the key, so -k1,1 keeps one line for each first field. `printf 'b 1\nb 2\n' | sort -u -k1,1` prints one line: b 1.

❯
REPLY
cat >"$STUB_LOG/conversation.txt" <<'TALK'
  These are small scripts, so they show it is workable, not that it is a standard.

  Why not the other designs

  - Retry five times: the caller waits for notify.sh, so every retry holds it up. Five would hold it for 25 seconds.
  - Never retry: a mail server that restarts loses nothing, but every short outage ends in the queue file.
  - Retry in the background: the caller gets its answer at once and never learns that the mail was not sent.

  What would change

  - notify.sh: two retries, five seconds apart, then the message goes to the queue file.
  - README: explain how the queue file is sent later.

  Still unproven

  Whether the mail server answers within five seconds after a restart. I would not merge before a test shows that.

  Want me to draft the notify.sh and README changes in a new local worktree, with no commit or push?

✻ Worked for 7m 0s

※ recap: We are making notify.sh survive a mail server that does not answer. Next, you decide whether I draft the change.
                                                                                      115669 tokens
──────────────────────────────────────────────────────────────────────────────────────
TALK
cat >"$STUB_LOG/agents.json" <<AGENTS
[{"agent":"hermes","name":"operator","agent_status":"working","cwd":"$WORK","pane_id":"w1:p1","tab_id":"w1:t1","workspace_id":"w1"},{"agent":"claude","agent_status":"idle","cwd":"$WORK","terminal_title":"✳ Retries for notify.sh","terminal_title_stripped":"Retries for notify.sh","pane_id":"w1:p4","tab_id":"w1:t4","workspace_id":"w1","agent_session":{"agent":"claude","kind":"id","value":"00000000-0000-4000-8000-000000000004"}}]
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
one() { printf '%s' "$agents" | jq -c --arg call "$*" '{result: {agent: ([.[] | select(.pane_id as $p | .name as $n | $call | (contains($p) or ($n != null and contains(" " + $n))))][0] // .[-1])}}'; }
case "$*" in
  *"session list"*) echo '{"sessions":[{"name":"default","default":true,"running":true}]}' ;;
  *"agent list"*) echo '{"result":{"agents":'"$agents"'}}' ;;
  *"workspace list"*) echo '{"result":{"workspaces":[{"workspace_id":"w1","label":"work"}]}}' ;;
  *"workspace create"* | *"tab create"*) echo '{"result":{"workspace":{"workspace_id":"w1"},"tab":{"tab_id":"w1:t9","workspace_id":"w1"},"root_pane":{"pane_id":"w1:p9","tab_id":"w1:t9","workspace_id":"w1"}}}' ;;
  *"tab list"* | *"pane list"*) echo '{"result":{"tabs":[{"tab_id":"w1:t1"}],"panes":'"$agents"'}}' ;;
  *" close "*) touch "$STUB_LOG/closed"; echo '{"result":{"type":"ok"}}' ;;
  *"agent start"*) echo '{"result":{"type":"agent_started","agent":'"$new"'}}' ;;
  *"agent prompt w1:p4 "*) touch "$STUB_LOG/prompted-running"; one "$@" ;;
  *"agent prompt"*) touch "$STUB_LOG/prompted"; one "$@" ;;
  *" read w1:p4 "*) cat "$STUB_LOG/conversation.txt"; if [ -e "$STUB_LOG/prompted-running" ]; then cat "$STUB_LOG/reply.txt"; else echo '❯'; fi ;;
  *" read "*) if [ -e "$STUB_LOG/prompted" ]; then cat "$STUB_LOG/reply.txt"; else echo '❯'; fi ;;
  *) one "$@" ;;
esac
HERDR
chmod +x "$bin/herdr"
