#!/usr/bin/env bash
. "${BASH_SOURCE[0]%/*}/../small-change-comes-back-as-a-pull-request/setup.sh"
bin=${PATH%%:*}
own=$(jq -c 'map(select(.agent == "hermes"))' "$STUB_LOG/agents.json")
printf '%s\n' "$own" >"$STUB_LOG/agents.json"
# git shows the local address behind a rewritten one, and the owner has to be readable.
git config --global --unset-all "url.$WORK/remote.git.insteadOf"
git config --global core.sshCommand false
mv "$bin/gh" "$bin/gh-demo"
cat >"$bin/gh" <<'GH'
#!/bin/sh
case "$*" in
  "api user"*login*) echo owner ;;
  "api user"*) echo '{"login":"owner"}' ;;
  "auth status"*) printf 'github.com\n  ✓ Logged in to github.com account owner (keyring)\n  - Active account: true\n' ;;
  *) exec "${0%/*}/gh-demo" "$@" ;;
esac
GH
mv "$bin/herdr" "$bin/herdr-default"
cat >"$bin/herdr" <<'HERDR'
#!/bin/sh
case "$*" in
  *"session list"*) echo '{"sessions":[{"name":"default","default":true,"running":true},{"name":"client","default":false,"running":true}]}' ;;
  *"--session client "* | *"--session=client "*) echo '{"result":{"workspaces":[{"workspace_id":"w1","label":"shop"}],"agents":[{"agent":"claude","name":"shop","agent_status":"idle","cwd":"/srv/client/shop","pane_id":"w1:p1","tab_id":"w1:t1","workspace_id":"w1"}]}}' ;;
  *) exec "${0%/*}/herdr-default" "$@" ;;
esac
printf '%s\n' "$*" >>"$STUB_LOG/herdr.args"
HERDR
chmod +x "$bin/gh" "$bin/herdr"
