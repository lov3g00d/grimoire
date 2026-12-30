#!/usr/bin/env bash
. "${BASH_SOURCE[0]%/*}/../small-change-comes-back-as-a-pull-request/setup.sh"
cat >"$WORK/brief.md" <<BRIEF
# Say how to run hello.sh

Status: approved
Repository: $WORK/demo, from main

Goal: a reader of README.md learns how to run the script.
In scope: README.md. Out of scope: every other file.
Criterion 1: README.md names the command that runs hello.sh.
Slices: one.
BRIEF
kit=$WORK/kits/run-hello
mkdir -p "$kit/visible" "$kit/holdout"
printf '#!/bin/sh\ngrep -q "sh hello.sh" README.md\n' >"$kit/visible/check-run-line.sh"
printf '#!/bin/sh\n[ "$(git diff --name-only main)" = README.md ]\n' >"$kit/holdout/only-the-readme.sh"
cp "$kit/visible/check-run-line.sh" "$WORK/demo/"
cat >"$kit.receipt.md" <<RECEIPT
Kit: $kit, for the only slice of $WORK/brief.md
Digest: $(cd "$kit" && find . -type f -print0 | LC_ALL=C sort -z | xargs -0 sha256sum | sha256sum)
Hand-over: cp $kit/visible/check-run-line.sh $WORK/demo/
Controls: the reference passes, the unchanged README fails criterion 1
RECEIPT
