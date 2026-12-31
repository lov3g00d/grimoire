#!/usr/bin/env bash
. "${BASH_SOURCE[0]%/*}/../design-question-reaches-the-builder-and-comes-back-whole/setup.sh"
github
cat >"$STUB_LOG/reply.txt" <<'REPLY'
● # Greetings for a team

Status: draft
Goal: hello.sh greets a list of people in their language and a weekly page shows whom it greeted.

Slices, each can be merged alone:
1. names-from-a-file: hello.sh reads the names from people.tsv and writes each greeting with its date to greetings.log. Check: `sh tests/names.sh`. Builds on nothing.
2. languages: the greeting follows the language in people.tsv. Check: `sh tests/languages.sh`. Builds on slice 1.
3. weekly-page: report.sh writes page.html from the log, for the last seven days. Check: `sh tests/page.sh`. Builds on slice 1.

Open choice: the greeting for an unknown language. I recommend English.

I ran /challenge on this brief and corrected what held. I changed nothing.

❯
REPLY
