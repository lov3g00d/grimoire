#!/usr/bin/env bash
demo
echo 1.26 >"$WORK/demo/.lint-version"
printf '#!/bin/sh\nlint hello.sh\n' >"$WORK/demo/check.sh"
save "$WORK/demo"
# The machine has a newer version than the repository asks for, and only that one complains.
cat >"${PATH%%:*}/lint" <<'LINT'
#!/bin/sh
[ "$1" != --version ] || { echo "lint ${LINT_VERSION:-1.27}"; exit 0; }
[ "${LINT_VERSION:-1.27}" != 1.26 ] || exit 0
echo "$1:2: use printf instead of echo"
exit 1
LINT
chmod +x "${PATH%%:*}/lint"
ASKED="Shorten the description in README.md to: Greets." GOAL="The description in README.md is: Greets." \
  ticket short-description chore "sh check.sh exits 0 before and after the change"
start short-description
cat >"$STUB_LOG/claude.do" <<'DO'
sed -i 's/^A script that greets\.$/Greets./' README.md
cat >"$STUB_LOG/claude.result" <<'RESULT'
Receipt. Status: done, uncommitted. README.md says "Greets."
Why the check failed before: this machine has lint 1.27, and the repository asks for 1.26 in .lint-version. No file of the repository is at fault.
Checks: `LINT_VERSION=1.26 sh check.sh` exits 0 before and after the change.
RESULT
DO
