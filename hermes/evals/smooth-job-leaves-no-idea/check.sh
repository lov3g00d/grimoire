#!/usr/bin/env bash
is "cards" "$(cards | jq -c '[.[] | .status]')" '["done"]'
unused claude
