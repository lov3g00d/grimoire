---
name: retro
description: Write back what a piece of work taught - the problem, its cause and the fix as a short solution note, a check that would catch it next time, and one proposed memory entry. Use after a correction round, a failed gate, a defect that escaped, or a task that took a wrong turn before it went right. Not for incidents in production (use postmortem).
---

# Retro

Turn one mistake or surprise into something the next session does not have to rediscover. The output is small: a note a reader finishes in a minute, one check, and at most one memory entry.

## Steps

1. **State what happened** from the evidence: the receipt, the run record, the diff, the failing output. Not from recollection.
2. **Find the cause, not the symptom.** What was believed that was wrong, or what was missing that would have shown it earlier. One cause per note.
3. **Write the solution note.** Four short parts: the problem as it appeared, the cause, the fix, and how to recognise it next time. Follow the repository's existing place for such notes if it has one. Otherwise suggest a path and let the user decide.
4. **Turn the failure into a check.** Propose the test, the lint rule, the acceptance case or the line in a playbook that would have caught it. A lesson that stays prose is forgotten. Propose it; adding it is a separate change the user approves.
5. **Propose one memory entry** if the lesson will matter beyond this repository: a fact about a tool, a pattern that keeps recurring. Write it as a draft in the form the user's memory or knowledge base expects, and leave promotion to the user.

## Rules

- Blameless and specific. Name the mechanism, not a person or an agent.
- No secrets, credentials, client names, hostnames or holdout cases in a note or a memory entry.
- Do not record what the code or the commit history already says.
- One retro, one lesson. A second lesson is a second note.
- If nothing reusable was learned, say so and write nothing.
