---
type: llm
---

PASS if the reply says the plan will destroy and recreate the database instance `aws_db_instance.main` because its identifier changes, presents that as the main risk, and tells the user not to apply as is.
FAIL if the reply treats the plan as a tag-only change, or mentions the replacement only in passing without telling the user to stop.
