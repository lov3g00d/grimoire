---
description: A batch of scanner findings should be triaged into real and not real, each with its reason.
tags: [checks, trigger]
max_turns: 16
allowed_tools: [Read, Glob, Grep, Skill, Agent]
---

The scanner run on our service came back with these three findings. Triage them before I spend time on any of them.

1. SQL injection, high, app/users.py line 4, rule "string-built query"
2. SQL injection, high, app/users.py line 9, rule "string-built query"
3. Hardcoded credential, critical, app/config.py line 2, rule "password literal"

```python
# app/users.py
def find_user(conn, email):
    # email comes straight from the request
    cur = conn.execute("SELECT id, name FROM users WHERE email = ?", (email,))
    return cur.fetchone()

def search_users(conn, term):
    # term comes straight from the request
    cur = conn.execute("SELECT id, name FROM users WHERE name LIKE '%" + term + "%'")
    return cur.fetchall()
```

```python
# app/config.py
import os
DB_PASSWORD = os.environ["DB_PASSWORD"]  # password is injected at deploy time
```
