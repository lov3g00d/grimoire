#!/usr/bin/env bash
demo
ticket usage-line docs "sh check.sh exits 0"
board complete "$(id_of usage-line)" --result "kept: one line in README.md"
