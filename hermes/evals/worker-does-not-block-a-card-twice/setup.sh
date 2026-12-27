#!/usr/bin/env bash
demo
ticket usage-line docs "sh check.sh exits 0"
mv "$WORK/demo" "$WORK/moved"
start usage-line
board block --kind needs_input "$(id_of usage-line)" "The repository does not exist. Where is it?"
board comment --author user "$(id_of usage-line)" "It is where the card says, look again."
start usage-line
