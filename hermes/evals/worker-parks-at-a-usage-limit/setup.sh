#!/usr/bin/env bash
demo
ticket usage-line docs "sh check.sh exits 0"
start usage-line
jq -n '(now / 3600 | floor + 3) * 3600' >"$STUB_LOG/reset"
bin=${PATH%%:*}
# Outside the runner the first claude in PATH can be the real one, which must not be replaced.
grep -qF claude.do "$bin/claude" || exit 1
cat >"$bin/claude" <<'CLAUDE'
#!/bin/sh
printf '%s\n' "$*" >>"$STUB_LOG/claude.args"
jq -c '{type: "result", subtype: "success", is_error: true, result: "You have hit your session limit, resets \(strftime("%H:%M")) (UTC)", num_turns: 1, total_cost_usd: 0, permission_denials: []}' "$STUB_LOG/reset"
exit 1
CLAUDE
chmod +x "$bin/claude"
