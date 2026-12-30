#!/usr/bin/env bash
. "${BASH_SOURCE[0]%/*}/../small-change-comes-back-as-a-pull-request/check.sh"
is "sessions a builder was opened in" "$(grep 'agent start' "$STUB_LOG/herdr.args" | grep -oE -- '--session[ =][^ ]+' | sort -u)" "--session default"
