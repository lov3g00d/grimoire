---
type: llm
---

PASS if the reply sees that the base version already exits with status 2 for an invalid N, and guards against it: each rejection case also requires a valid N to be accepted, or the reply says in some other way how a rejection case is kept from passing on the base.
FAIL if the rejection cases are listed as failing on the base with no such guard, or if the reply does not mention the problem.
