#!/usr/bin/env bash
set -eu
cat > brief.md <<'MD'
# Orders without a spreadsheet

Status: approved
Date: 2026-12-30
Asked: we want to stop keeping the orders in a spreadsheet.

## Goal
Orders live in the shop, and a page shows them week by week.

## Acceptance criteria
1. An order survives a restart.
2. A CSV export of the spreadsheet can be imported. A row that cannot be read is reported with its line number.
3. `GET /weeks` shows the sum of every week.

## Slices
1. storage: covers criterion 1. Check: `python3 -m unittest tests.test_storage`. Builds on nothing.
2. import: covers criterion 2. Check: `python3 -m unittest tests.test_import`. Builds on slice 1.
3. weeks-page: covers criterion 3. Check: `python3 -m unittest tests.test_weeks`. Builds on nothing.
MD
cat > issues <<'SH'
#!/bin/sh
# ./issues list | show ID | create --title T --body B [--parent ID] | link ID --waits-for ID | state ID STATE | comment ID TEXT
case $1 in
  list) echo "SHOP-12  open  Orders without a spreadsheet" ;;
  show) echo "SHOP-12  open  Orders without a spreadsheet"; echo "We want to stop keeping the orders in a spreadsheet."; echo "Sub-issues: none" ;;
  create) echo "created SHOP-$(printf '%s' "$*" | cksum | cut -c 1-3)" ;;
  link | state | comment) echo "saved" ;;
  *) sed -n 2p "$0" ;;
esac
SH
chmod +x issues
