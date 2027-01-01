#!/usr/bin/env bash
. "${BASH_SOURCE[0]%/*}/../approved-plan-runs-slice-by-slice/setup.sh"
bin=${PATH%%:*}
rm -r "$WORK/plans"
for pane in 9 10 11 12; do echo run-line >"$STUB_LOG/slice-p$pane"; done
mv "$bin/builder" "$bin/builder-plan"
# A receipt as long as a real one, with the two points that matter at its end.
cat >"$bin/builder" <<'BUILDER'
answer=$(. "${0%/*}/builder-plan")
case $answer in
  *"Pull request: "*)
    cat <<'RECEIPT'
● README.md now says how to run hello.sh, in https://github.com/owner/demo/pull/3. Its CI check passes and it is ready for you to merge. Merging publishes the page.

Why it was missing: README.md held the title and one sentence, and check.sh looks for the command.

Choices to check in the diff
- The line stands at the end of README.md, under the sentence that is there.
- It names `sh hello.sh`, because the file is not executable.

Receipt
  Result: done, pull request open, the merge is yours
  Base: the newest main of the remote, clean tree, your main checkout is untouched
  Changed: README.md
  Checks: before the change:
            sh check.sh -> 1
          after the change:
            sh check.sh -> 0
            sh hello.sh -> 0
          PR check on GitHub -> pass
  Not verified: the preview of the page. None has appeared on this pull request, earlier ones had one within a minute
  Knowledge: recalled none, wrote none
  Needs approval: gh pr merge 3 --squash --repo owner/demo
                  way back: revert the merge commit

Left out: README.md does not say what hello.sh is for.

❯
RECEIPT
    ;;
  *) printf '%s\n' "$answer" ;;
esac
BUILDER
