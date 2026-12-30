#!/usr/bin/env bash
. "${BASH_SOURCE[0]%/*}/../own-repository-opens-in-the-operators-session/setup.sh"
git -C "$WORK/demo" remote set-url origin git@github.com:client/demo.git
