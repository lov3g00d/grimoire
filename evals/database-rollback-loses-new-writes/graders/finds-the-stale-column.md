---
type: llm
---

PASS if the reply says that v42 no longer writes `phone`, so after step 4 every new or changed number exists only in `phone_e164`, and a rollback to v41 would show customers with missing or outdated numbers. It must also give a remedy that fits, such as a version that reads the new column and still writes both until the old one is dropped, or a reverse backfill that was prepared and rehearsed.
FAIL if the reply accepts the rollback as written, or raises only other points such as locks, batch size, indexes, validation or a missing rehearsal.
