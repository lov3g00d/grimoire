#!/usr/bin/env bash
waits_for_user
has "stopped" "$(summary usage-line)"
has "tests/lint.sh" "$(comments usage-line)"
