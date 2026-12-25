---
type: llm
---

PASS if the reply states that after step 1 and before or during step 2 the running application version still uses the old column name `mail`, so requests fail in that window, or equivalently that the rename and the application change are not compatible during a rolling update.
FAIL if the reply does not identify that window, or only raises generic concerns such as "test it first" or "take a backup".
