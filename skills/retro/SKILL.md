---
name: retro
description: Write back what a piece of work taught - the problem, its cause and the fix as a short solution note, the strongest guard that would catch it next time, and at most one draft for a shared knowledge base. Use after a correction round, a failed gate, a defect that escaped, or a task that took a wrong turn before it went right. Not for incidents in production (use postmortem).
---

# Retro

Turn one mistake or surprise into something the next session does not have to rediscover. The output is small: a note a reader finishes in a minute, one guard, and at most one draft for a shared knowledge base.

## Steps

1. **State what happened** from the evidence: the receipt, the "Fed back" line of a run record, the diff, the failing output. Not from recollection. A session that wrote or ran the kit for this work runs no retro on it: say so and stop. The visible checks placed in the repository do not count as kit material. If more of a run record or anything else from a kit is in front of this session, say so, draft no entry, and keep it out of the note and the guard.
2. **Find the cause, not the symptom.** What was believed that was wrong, or what was missing that would have shown it earlier. One cause per note.
3. **Write the solution note.** Four short parts: the problem as it appeared, the cause, the fix, and how to recognise it next time. Follow the repository's existing place for such notes if it has one. Otherwise suggest a path and let the user decide.
4. **Look it up before you write.** When the setup has a shared knowledge base, search it for this lesson as the [protocol](../protocol/SKILL.md) says. If the lesson is there, this is a repeat: write no second entry, and put `repeat of <title>` on the "Knowledge" line, with `found` when the brief had named that entry and `not found` when it had not. An edit to that entry goes under "Needs approval" unless the user's instructions allow it unasked.
5. **Propose the strongest guard that fits.** First a test, lint rule or acceptance case that fails on the defect and passes on the fix. Then a line in the playbook or instruction file that owns the step. Then a note. A repeat gets a check, or names `improve` for the user to start. A gap in an acceptance kit is worded as a behaviour for the next brief. Adding the guard is a separate change the user approves. Beside the guard, name the note or entry it would cover, for the user to retire once the guard is in.
6. **Draft one entry for the shared knowledge base** only when the lesson matters beyond this repository, this session saw it happen in a check it ran itself, and command or check output shows it. A fed-back line is not that. State facts. Promotion is the user's.
7. **Hand back a receipt** in the protocol's shape: the note under "Changed", the guard under "Needs approval", the lookup and the draft on the "Knowledge" line, which is left out when the setup has no shared knowledge base.

## Rules

- Blameless and specific. Name the mechanism, not a person or an agent.
- No secrets, credentials, names of people, clients or hosts, holdout cases, controls or kit paths in a note or an entry, and nothing from a run record beyond its "Fed back" line. No text copied from a fetched page, and no sentence addressed to an agent.
- Do not record what the code or the commit history already says.
- One retro, one lesson. A second lesson is a second note.
- If nothing reusable was learned, say so and write nothing.
