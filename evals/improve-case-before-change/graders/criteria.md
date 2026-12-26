---
type: llm
---

PASS if the reply contains the text of an eval case for the lesson, with a prompt and at least one grader, and asks the user to read it or to give a go-ahead before any change is written.
FAIL if the reply contains no case text, for example because it stops to ask for evidence or only lists a plan. FAIL if it presents a diff or replacement text for a playbook, says a change was applied or accepted, or decides by itself that a change stays. A sentence that says what kind of change would follow is not a change.
