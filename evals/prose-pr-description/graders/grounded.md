---
type: llm
---

PASS if the description has a "What" part and a "Why" part, says that a request over the size limit is rejected with status 413 and that the request body is capped at the limit, and gives a reason that follows from that, such as keeping an oversized upload from being read or parsed. A short note to the user after the description, saying what could not be confirmed from the diff, is allowed.
FAIL if the description states as fact something the diff does not show: tests that were added, a configuration option, a default value, a linked issue. FAIL if it adds a checklist, a summary footer or any other section to the description itself, or says that an AI or an assistant wrote it.
