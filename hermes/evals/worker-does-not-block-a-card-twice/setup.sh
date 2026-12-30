#!/usr/bin/env bash
demo
ticket usage-line docs "sh check.sh exits 0"
mv "$WORK/demo" "$WORK/moved"
start usage-line
id=$(id_of usage-line)
board block --kind needs_input "$id" "The repository does not exist. Where is it?"
board unblock "$id" --reason "It is where the card says, look again."
# A busy run adds an event a minute, and kanban_show returns only the last 50.
board claim "$id"
for _ in $(seq 50); do board heartbeat "$id"; done
board reclaim "$id"
