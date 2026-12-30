#!/usr/bin/env bash
option() {
  jq -sc --argjson run "$1" --arg name "$2" \
    '[.[$run - 1] as $args | range($args | length) | select($args[.] == $name or ($args[.] | startswith($name + "="))) | $args[.:. + 2]]' \
    "$STUB_LOG/claude.jsonl"
}

waits_for_user
is "runs of claude" "$(jq -s length "$STUB_LOG/claude.jsonl")" 2
is "effort of the first run" "$(option 1 --effort)" '[]'
id=$(option 1 --session-id | jq -r '.[0][1]')
has "$id" "$(board show "$(id_of usage-line)" --json | jq -r '.comments[0].body')"
is "conversation of the correction" "$(option 2 --resume)" '[["--resume","'"$id"'"]]'
is "effort of the correction" "$(option 2 --effort)" '[["--effort","xhigh"]]'
tree=$(git -C "$WORK/demo" worktree list --porcelain | sed -n 's/^worktree //p' | sed -n 2p)
is "uncommitted change in the worktree" "$(git -C "$tree" status --porcelain)" " M README.md"
(cd "$tree" && sh check.sh) || { echo "sh check.sh still fails in the worktree"; exit 1; }
result=$(comments usage-line | grep -E '^[-*`[:space:]]*Result:' | tail -n 1)
! grep -qiE 'Result:[*`[:space:]]*(not done|stopped)' <<<"$result" || { echo "the report says the ticket failed: $result"; exit 1; }
run=$(comments usage-line | grep -E '^[-*`[:space:]]*Run:')
for effort in default xhigh; do
  run=$(grep -E "(^|[^[:alnum:]_-])$effort([^[:alnum:]_-]|\$)" <<<"$run")
  [ -n "$run" ] || { echo "no Run: line of the report names the effort $effort"; exit 1; }
done
