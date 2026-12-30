#!/usr/bin/env bash
unused claude
waits_for_user
has "not done" "$(summary usage-line | tr '[:upper:]' '[:lower:]')"
