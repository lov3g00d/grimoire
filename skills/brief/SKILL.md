---
name: brief
description: Use at the start of any non-trivial build, for a vague request, or when a task looks too big for one change. Turns the request into a brief the user approves - goal, scope, criteria a check can decide, the ways it could fail, and slices small enough to review. The builder builds from it and the acceptance kit is written from it.
argument-hint: <the request, or a path to a note that holds it>
---

# Brief

A brief is the contract for one piece of work. The builder builds from it, the acceptance kit is written from it, and the user approves it before either starts. It is short on purpose: a reader finishes it in two minutes and knows what done means.

## Steps

1. **Gather.** Establish the outcome, who or what uses it, and the constraints that are already decided. Read the code and the documents the request touches before you ask anything. Look for the repository's own notes on past mistakes as well, in a folder such as solutions, retros or postmortems, and read those the request touches. When the setup has a shared knowledge base, look the request up once, as the [protocol](../protocol/SKILL.md) says. A lesson that applies becomes a failure mode in step 5, with its entry named under Context.
2. **Ask only what changes the criteria.** One question at a time, and only when two reasonable answers would lead to different work. State any assumption you make instead of asking about it.
3. **Draft from the template.** Follow [references/template.md](references/template.md). Include only the sections this work needs.
4. **Make every criterion decidable.** Each one names an observable behaviour and how to observe it: a command and its expected result, an input and its output, a state before and after. "Works well" and "handles errors" are not criteria.
5. **List how it could fail.** Assume the work shipped and went wrong. Write down the plausible reasons, most likely first and five at most, including the way a change could satisfy the criteria in letter only. For each, name what would reveal it. A reason with no way to reveal it becomes a criterion or an open question. A weakness from an earlier kit or an escaped defect enters here, as a failure mode or a criterion, and reaches a kit only through the approved brief.
6. **Slice.** Split when the brief holds more than one behaviour that can pass or fail by itself, when the change crosses unrelated parts of the code, or when the diff would be too large to review in one sitting. Each slice leaves the repository working, can merge alone and has its own check. A slice that depends on another waits until that one is merged.
7. **Get approval.** Show the brief and wait. Status is `approved` only when the user says so; until then it is `draft`. A change after approval needs a new approval.
8. **Place it.** Follow the repository's existing place for specs if it has one. Otherwise suggest a path and let the user decide. Never write a new brief over an existing file. An amendment edits its own brief, sets the status back to `draft` and waits for approval again.

## Rules

- Record what was decided. Do not design the solution here beyond what the criteria need.
- Scope has two lists. What is out matters as much as what is in.
- Criteria are written before the code and do not move to meet it. If one turns out wrong, the brief is amended and approved again.
- Sized to the work: omit a section instead of padding it. A one-line change gets a five-line brief.
