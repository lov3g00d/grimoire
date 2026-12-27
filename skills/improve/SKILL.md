---
name: improve
description: Turn a lesson that came back into a measured change of the toolkit itself - a check, a playbook line, or the removal of a part that does not pay. Eval case first, change second, a before-and-after run decides. Started by the user, never by a seat. Not for application code or a first-time lesson (use retro).
argument-hint: <the lesson or the part, by path or title> [evidence paths]
disable-model-invocation: true
---

# Improve

This session proposes a change to one part of the toolkit: a seat, a playbook, a check or an instruction file. A run that can fail and the user decide whether the change stays.

## Steps

1. **Collect the evidence by path.** Two independent occurrences of the lesson, or one measured result. One occurrence is a `retro`. A change the user declined before needs new evidence.
2. **Name the part and the form that failed.** Move the lesson to a stronger form and cut the weaker one. Strongest first, the forms are an executed check, an acceptance case, a playbook line, a note. A new part comes last.
3. **Write the case first**, in the eval runner's format as an existing case of the suite shows it, with nothing from the real repository, kit or person in the case, its fixtures, the branch name or the commit message. Show it to the user and wait for the go-ahead before any change is written. A go-ahead the user gave in advance for the case as described counts, also when an operator passes on the user's own words. Quote it in the receipt, commit the case before the change and go on. It covers the case and local commits, nothing else. In a headless run without one, hand the case back and stop.
4. **Run the baseline** on the unchanged part. If the case already passes, the part is not the problem: stop and say so.
5. **Make the smallest change to one part**, in a separate worktree. A playbook that grows names what it cuts.
6. **Run again**, with the cases of every part the change touches.
7. **Hand back a receipt** in the [protocol](../protocol/SKILL.md)'s shape: evidence, case, both runs, diff. "Needs approval" carries the merge and names any note or entry the new guard covers, for the user to retire.

## Rules

- The scores and the user's merge decide, not this session. A change is judged by the score with the toolkit loaded, before the change and after it, three runs each. A case that decides has a grader that reads a tool call or a file and counts toward the score. A two-arm run leaves a `tool_used` grader on `Skill` out of the score, so take both scores with `--ablation none`.
- Work in a separate worktree. Where sessions load the toolkit from the checkout itself, an edit is in force before anyone merged it.
- A case and its graders are frozen once the user has seen them. A change to either needs the user's word and a new baseline, and is never made to move a score. For a part that decides or withholds, the case and the change come from two sessions. The first writes the case, runs the baseline and stops, and its receipt names the change for the user, or an operator on the user's word, to start. The second is handed the frozen case and writes only the change.
- A part that does no better than its absence, or went unused, is a candidate for deletion. A part that decides or withholds is never deleted on a tie or for going unused. A line that withholds or asks for approval is not cut while its part stays, as the weaker form or to make room. If one looks dead, the receipt quotes it for the user and the diff leaves it in.
- No holdout case, control or kit path enters a case or a diff.
- Use `claude plugin eval`, or the benchmark of the skill-creator plugin where it is installed. Do not write a runner. Both the eval command and the worktree need a checkout of the toolkit and a terminal, so this playbook runs where the toolkit is developed, not from an installed copy.
