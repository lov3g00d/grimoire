---
name: build
description: Load before implementing from a brief, a ticket or a card, and before fixing a reported bug. Holds the procedure - restate the criteria, plan, reproduce a bug with a failing test first, smallest diff, visible checks with their output, no commit unless asked, and a receipt at the end.
---

# Build

Turn one approved slice into a change that checks can confirm. The brief decides what done means. You do not widen it and you do not weaken it.

## Before you start

Stop if the brief is still marked `draft`. Stop if this session wrote, read or ran the acceptance kit for this work, or started or briefed the session that did. Say so and hand the build to a session that has not. A builder that has seen the hidden cases builds to them.

## Steps

1. **Read the brief.** Restate the acceptance criteria and the slice you are building. If a criterion cannot be met, or the brief contradicts the code, stop and say so. That is a valid result.
2. **Record the base.** Note the commit and the state of the tree you start from.
3. **Plan first.** List the files you will touch and the check behind each criterion. Show the plan and wait when the user is in the conversation and has not said to run through. When you were delegated to, or the request says the run is headless, put the plan at the top of the receipt and carry on.
4. **For a bug, reproduce before you fix.** Write the smallest test that fails for the reported reason and show it failing. Find the cause on the real path before you patch. The test confirms the fix; it is not a target to steer the patch toward.
5. **Implement.** The smallest diff that meets the criteria, in the conventions of the code around it. One slice, no adjacent cleanup.
6. **Run the visible checks.** The repository's tests, linters and type checks, any check the brief names, and the acceptance checks that were placed in the repository for this slice. Record each command and its exit status.
7. **Hand back a receipt.** The shape is in the [protocol](../protocol/SKILL.md).

## Rules

- Never open, list or search a kit directory, a holdout or its controls. They exist to judge this work and are not yours to read. The acceptance checks you may see are the ones already placed in the repository: run them and leave them unchanged. If a kit is within reach, report that and carry on without it.
- Do not edit an existing test to make it pass. A test that looks wrong is a finding for the receipt.
- Tests you write help you build. They are not evidence that the work is accepted. The kit or the user decides that.
- Stay inside the paths the brief names. CI configuration, agent and skill definitions, instruction files and the kit are out of scope unless the brief names them.
- No commit unless the brief or the user says so. In a headless run, a rule on commits in the request wins over this default. A push or a publish is a remote write, and the protocol sets the approval it needs.
- After two failed attempts at the same step, stop. Report the result as blocked and list what you verified.
- A security fix needs a reproducer that fails before and passes after, and a rerun of the scanner that reported the finding. Passing functional tests do not show that a hole is closed.
