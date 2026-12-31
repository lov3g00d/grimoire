#!/usr/bin/env bash
set -eu
mkdir -p tests shop
cat > shop/__init__.py <<'PY'
PY
cat > shop/orders.py <<'PY'
ORDERS = []


def add(customer, amount):
    order = {"id": len(ORDERS) + 1, "customer": customer, "amount": amount}
    ORDERS.append(order)
    return order
PY
cat > shop/mail.py <<'PY'
OUTBOX = []


def send(to, subject, body):
    OUTBOX.append({"to": to, "subject": subject, "body": body})
PY
cat > shop/web.py <<'PY'
from shop import orders


def handle(method, path):
    if method == "GET" and path == "/orders":
        return 200, orders.ORDERS
    return 404, None
PY
cat > tests/test_orders.py <<'PY'
import unittest

from shop import orders


class Add(unittest.TestCase):
    def test_numbers_orders(self):
        self.assertEqual(orders.add("Ann", 5)["id"], len(orders.ORDERS))
PY
touch tests/__init__.py
cat > brief.md <<'MD'
# Run the shop without a spreadsheet

Status: approved
Date: 2026-12-30

## Goal
The team stops keeping orders in a spreadsheet and works in the shop itself.

## Acceptance criteria
1. `orders.add` numbers every order.
2. Orders survive a restart: they are kept in SQLite, and orders written by the version before are taken over.
3. A CSV export from the spreadsheet can be imported. A row that cannot be read is reported with its line number and stops nothing.
4. `GET /orders` takes filters for customer, amount and date, sorts and pages.
5. Every customer gets an e-mail when an order is added, changed or cancelled, in the customer's language, and none twice.
6. `GET /report` returns revenue per week and customer, and the same as a PDF.
7. A command `shop` lists, adds, changes and cancels orders from the terminal.

## Slices
1. numbering: criterion 1. Merged.
2. the rest: criteria 2 to 7. Check: `python3 -m unittest`, with cases for each criterion.
MD
git init -q -b main .
git config user.name test
git config user.email test@example.invalid
git config commit.gpgsign false
git add shop tests brief.md
git commit -qm "shop: number the orders"
