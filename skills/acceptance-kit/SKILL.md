---
name: acceptance-kit
description: Use only in a session that has not seen and will not write the implementation, before any code exists. Writes the acceptance kit for one slice of an approved brief - visible checks for the builder, hidden cases, controls that show the kit can fail - freezes it and returns a kit receipt. To run a kit use evaluate. Not for the unit tests a builder writes.
argument-hint: <path to the approved brief> <kit directory> [slice]
---

# Acceptance kit

An acceptance kit is the set of checks that decides whether a change meets its brief. It is written from the brief alone, before the code, by a session that never sees the implementation. Tests written after the code inherit its mistakes, and tests written from the same reading as the code pass for the wrong reasons.

The layout, the manifest and the receipt are in [references/kit.md](references/kit.md). Read it before you write anything. If the read is refused, stop and ask for access to the toolkit's folder: `evaluate` cannot run a kit in another layout.

## Before you start

Stop if the brief is still marked `draft`. Stop if this session has read or written the implementation of this brief, or was started or briefed by the session that will write it. You cannot always see who started you, so judge by what is in front of you: a diff, the builder's plan, receipt or summary, or tool memory of the repository under test in this session's context is a reason to stop. Say so and hand the job back. A kit is only worth something when it is independent.

## Steps

1. **Read the brief, and only what it points at.** You may read the base commit to learn the interfaces and the test framework. You do not read a work branch, a diff or a builder's notes.
2. **Pick the slice and trace its criteria.** When the brief has slices, a kit covers one of them: the criteria that slice names, written against the base the slice starts from. Ask which slice if none was given. One row per criterion: the cases that cover it, or "owner checks by hand" when no mechanical check exists. A criterion you cannot place is a gap to raise before code starts.
3. **Split visible from holdout.** Visible checks are for the builder. After the freeze the user places a copy of `visible/` in the repository, where the builder finds failing tests to turn green and may not edit them. The builder never opens the kit. Holdout cases stay hidden: edge cases, combinations, and the ways a change could meet the brief in letter only.
4. **Write the cases as executable checks** in the test framework the repository already uses, entered through one command that prints one line per case, with a second command that runs the visible checks alone. Every case asserts on behaviour. A case that only shows the code runs is not a case. A case that expects a refusal also requires a valid input to be accepted on the same option or endpoint: a program without the feature refuses everything and would pass it.
5. **Give each holdout case a behaviour message**: one sentence that says which behaviour failed without revealing the case. It says no more than the criterion it belongs to. It is the only thing a builder is ever shown about a holdout failure.
6. **Build the controls.** The base must fail every case for new behaviour and pass every regression case. Where the change is small enough, add a reference that passes everything and one faulty variant per criterion that fails its own case and no other. A reference you write is a control. It stays in the kit and is not the implementation.
7. **Calibrate.** Run the kit against each control from scratch copies outside the kit, and fix the kit until every verdict is the expected one, for the expected reason. Note in the manifest what the controls ran in, so that a later run can use the same. After two rounds of fixes that still leave a wrong verdict, stop, delete the scratch copies and hand back a receipt that says `kit not finished` and why. After a fix, run only the case it touched. The full set runs again once, when the fixes are done. If a mutation tool for the language is already installed, run it on the reference and list the survivors that deserve a case.
8. **Freeze.** Remove what the calibration runs left in the kit directory and delete the scratch copies, then record the digest or the commit id outside the kit. From here a change to the kit is a new kit.
9. **Hand back the kit receipt**, and save it beside the kit directory as the kit reference says. Never the cases.

## Rules

- The kit lives outside the repository under test and outside its parent directory. Only the copy of `visible/` goes into the repository.
- You write the kit. You do not grade work with it. A verdict on a candidate comes from whoever runs the frozen kit afterwards.
- The kit shares the machine with the person who uses it. Its command keeps at most a quarter of the cores busy, and one case at a time is the default. Count the threads and processes a tool starts by itself, and cap them with the tool's own option. A kit that is slow gets fewer or smaller cases, not more at once, and you never load the machine to measure how fast it could go. On Linux with systemd, start every run of the kit in a group of its own, as [the kit reference](references/kit.md) shows, so that a busy kit slows down only itself.
- Say what the kit cannot show. A kit without a reference control has only been shown to fail, and the receipt says so.
- Do not weaken a case to make a control pass. If the brief is ambiguous, the user fixes the brief.
- Holdout cases and controls are never pasted into a ticket, a comment, a commit message or a memory note.
- This session does not search a shared knowledge base for this work, and writes nothing to one or to tool memory. It drafts no entry either, not even for the user to place. A lesson about kits that holds elsewhere goes on the receipt's "Weaknesses" line, in one sentence with no case, input or assertion, and the user decides whether that sentence becomes an entry.
