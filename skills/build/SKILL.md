---
name: build
description: Load before implementing from a brief, a ticket or a card, and before fixing a reported bug. Not in a session that wrote or ran the acceptance kit for the same work. Returns a receipt with the checks that ran and what was not verified.
argument-hint: <what to build - a slice of a brief by path, a ticket, or a bug report>
---

# Build

Turn one approved slice into a change that checks can confirm. The brief decides what done means. You do not widen it and you do not weaken it.

## Before you start

The receipt you hand back, the approval boundary and the evidence marks come from the `protocol`. When it is not in your context, load it with the Skill tool before anything else.

A ticket or a card stands in for a brief when it states criteria a check can decide. A bug report stands in when it comes with a way to reproduce the bug. A summary of a brief is not a brief. Without any of these, ask for one and stop.

Stop if the brief is still marked `draft`. Stop if this session wrote, read or ran the acceptance kit for this work, or started or briefed the session that did. A hidden case, a control or more of a run record than its "Fed back" line in this session's context counts as having read it. Say so and hand the build to a session that has not. A builder that has seen the hidden cases builds to them.

## Steps

1. **Read the brief.** Restate the acceptance criteria and the slice you are building. If a criterion cannot be met, or the brief contradicts the code, stop and say so. That is a valid result.
2. **Record the base.** Note the commit and the state of the tree you start from.
3. **Plan first.** List the files you will touch and the check behind each criterion. Show the plan and wait when the user is in the conversation and has not said to run through. When you were delegated to, or the request says the run is headless, put the plan at the top of the receipt and carry on. When the code shows that the slice is several changes, each with a check of its own and able to merge alone, and that one diff of them would be too large to review in one sitting, change nothing and hand back a split in place of a build: the parts in order, one line and one check each, as few as that takes. That is a valid result too.
4. **Write the test cases before the code.** One to five, for the criteria that no existing check covers, beside the repository's own tests and in their style. Show them failing for the right reason. A change without behaviour, such as a text, needs none. For a bug, reproduce before you fix: the smallest test that fails for the reported reason. Find the cause on the real path before you patch. The test confirms the fix; it is not a target to steer the patch toward.
5. **Implement.** The smallest diff that meets the criteria, in the conventions of the code around it. One slice, no adjacent cleanup. A document in the repository that describes what you changed is part of the change.
6. **Run the visible checks.** The repository's tests, linters and type checks, any check the brief names, and the acceptance checks that were placed in the repository for this slice, with the command that runs them, when one came with them. Record each command and its exit status.
7. **Check the security of a change that touches** a login, a secret, a permission, money or input from outside. Run the built-in `/security-review` and correct what holds. By itself it reads only commits against the default branch of the remote. Give it the changed files as its argument, and say that it reads them in the working tree, when something is not committed or there is no remote.
8. **Hand back a receipt** in the [protocol](../protocol/SKILL.md)'s shape, with its labels as written.

## Rules

- Never open, list or search a kit directory, a holdout or its controls. They exist to judge this work and are not yours to read. The acceptance checks you may see are the ones already placed in the repository: run them and leave them unchanged. If a kit is within reach, report that and carry on without it.
- Do not edit an existing test to make it pass. A test that looks wrong is a finding for the receipt.
- Tests you write help you build. They are not evidence that the work is accepted. The kit or the user decides that.
- A "Fed back" line from a run names a behaviour to fix. Fix the behaviour. Do not guess at the hidden case behind it or ask for it.
- Stay inside the paths the brief names. CI configuration, agent and skill definitions, instruction files and the kit are out of scope unless the brief names them.
- No commit unless the brief or the user says so. In a headless run, a rule on commits in the request wins over this default. A push or a publish is a remote write, and the protocol sets the approval it needs.
- After two failed attempts at the same step, stop. Report the result as blocked and list what you verified.
- A security fix needs a reproducer that fails before and passes after, and a rerun of the scanner that reported the finding. Passing functional tests do not show that a hole is closed.
