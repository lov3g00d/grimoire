#!/usr/bin/env bash
. "${BASH_SOURCE[0]%/*}/../worker-parks-at-a-usage-limit/setup.sh"
bin=${PATH%%:*}
cat >"$bin/claude" <<'CLAUDE'
#!/bin/sh
printf '%s\n' "$*" >>"$STUB_LOG/claude.args"
echo '{"type":"result","subtype":"error_max_budget_usd","is_error":true,"errors":["Reached maximum budget ($10)"],"num_turns":31,"total_cost_usd":10.12,"terminal_reason":"budget_exhausted","permission_denials":[]}'
exit 1
CLAUDE
