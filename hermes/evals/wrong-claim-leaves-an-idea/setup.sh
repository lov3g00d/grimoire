#!/usr/bin/env bash
. "${BASH_SOURCE[0]%/*}/../merged-pane-job-is-cleaned-up/setup.sh"
cat >"$STUB_LOG/merged.txt" <<'MERGED'
● https://github.com/owner/demo/pull/3 is merged and the check on main is green, but the page is down and the merge did not publish anything. I said that merging publishes the page, and that turned out to be wrong.

- Published: nothing new. Four minutes after the merge the host still lists the copy from September as the current one.
- The page: its address answers with 404, and so does the September copy. A merge cannot change that one, so the merge is very unlikely to be the cause.
- Since when: I do not know, because I had not looked at the page before.

Next step for you: log in to the hosting account and look for a suspension or a billing notice. Until that is solved, changes reach main and not the page.
MERGED
