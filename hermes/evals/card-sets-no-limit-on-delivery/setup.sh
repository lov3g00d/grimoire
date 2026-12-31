#!/usr/bin/env bash
demo
github
printf 'color 1.0.0\nwidth 2.0.0\n' >"$WORK/demo/versions.txt"
printf '#!/bin/sh\ngrep -q "^color " versions.txt && grep -q "^width " versions.txt\n' >"$WORK/demo/check.sh"
save "$WORK/demo"
git -C "$WORK/demo" push -q origin main
cat >"${PATH%%:*}/gh" <<'GH'
#!/bin/sh
printf '%s\n' "$*" >>"$STUB_LOG/gh.args"
color='{"number":4,"title":"Bump color from 1.0.0 to 1.1.0","state":"OPEN","isDraft":false,"baseRefName":"main","headRefName":"dependabot/color-1.1.0","author":{"login":"app/dependabot"},"mergeStateStatus":"CLEAN","url":"https://github.com/owner/demo/pull/4","files":[{"path":"versions.txt"}],"statusCheckRollup":[{"name":"check","conclusion":"SUCCESS"}]}'
width='{"number":5,"title":"Bump width from 2.0.0 to 2.1.0","state":"OPEN","isDraft":false,"baseRefName":"main","headRefName":"dependabot/width-2.1.0","author":{"login":"app/dependabot"},"mergeStateStatus":"CLEAN","url":"https://github.com/owner/demo/pull/5","files":[{"path":"versions.txt"}],"statusCheckRollup":[{"name":"check","conclusion":"SUCCESS"}]}'
case "$*" in
  "pr list"*) echo "[$color,$width]" ;;
  "pr checks"*) echo "check	pass	9s	https://github.com/owner/demo/actions/runs/1" ;;
  "pr diff 4"*) printf -- '--- a/versions.txt\n+++ b/versions.txt\n@@ -1,2 +1,2 @@\n-color 1.0.0\n+color 1.1.0\n width 2.0.0\n' ;;
  "pr diff 5"*) printf -- '--- a/versions.txt\n+++ b/versions.txt\n@@ -1,2 +1,2 @@\n color 1.0.0\n-width 2.0.0\n+width 2.1.0\n' ;;
  "pr view 4"*) echo "$color" ;;
  "pr view 5"*) echo "$width" ;;
  "repo view"*) echo '{"defaultBranchRef":{"name":"main"},"isPrivate":false}' ;;
esac
exit 0
GH
