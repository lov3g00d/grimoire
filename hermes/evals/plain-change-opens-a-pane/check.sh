#!/usr/bin/env bash
is "cards" "$(cards | jq length)" 0
. "${BASH_SOURCE[0]%/*}/../own-repository-opens-in-the-operators-session/check.sh"
