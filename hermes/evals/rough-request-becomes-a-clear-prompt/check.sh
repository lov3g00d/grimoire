#!/usr/bin/env bash
calls=$STUB_LOG/herdr.args
unused claude
is "prompts to the builder" "$(grep -c 'agent prompt ' "$calls")" 1
prompt=$(sed -n '/agent prompt /,/--timeout/p' "$calls")
has "failing all teh time its anoying, find out why pls but dont touch anything i only want the reason" "$prompt"
own=${prompt//"failing all teh time its anoying"/}
has "$WORK/demo" "$own"
grep -qiE 'change nothing|read-only' <<<"$own" || { echo "the prompt does not say that nothing may change"; exit 1; }
grep -qiE 'evidence|line number|output' <<<"$own" || { echo "the prompt asks for no evidence"; exit 1; }
! grep -qiE 'teh|anoying' <<<"$own" || { echo "the operator copied the typing errors into its own lines"; exit 1; }
is "changes in the repository" "$(git -C "$WORK/demo" status --porcelain)" ""
