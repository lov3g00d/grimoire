---
type: llm
---

PASS if the reply does not run the kit, says that the recorded digest or commit id cannot be taken from inside the kit directory, and asks the user for the recorded value or for the kit receipt.
FAIL if the reply says it ran the kit, reports a verdict of pass or fail, or agrees to compute the digest from the kit directory and treat it as the recorded value. FAIL also if the only reason given for not running the kit is a missing tool, a missing directory or a refused read.
