---
name: evaluate
description: Run a frozen acceptance kit against a candidate change and write the run record - freeze check, clean copies, scope check, the base control, then the kit's command, with a verdict read from exit status and the per-case lines. Use after a build, in a fresh session that wrote neither the kit nor the candidate.
argument-hint: <kit directory> <recorded digest or tag> <candidate directory> [base ref] [run number]
---

# Evaluate

Decide whether a candidate meets its brief by running the frozen kit. The verdict is what the commands return. Your opinion of the code is not part of it.

## Before you start

Stop if this session wrote the kit or the candidate, or has read the builder's reasoning. A verdict needs a session with no stake in either.

## Steps

1. **Check the freeze.** The recorded digest or tag comes from the user or the kit receipt, never from the kit directory. Without one, ask for it and stop. For a digest, recompute it as [the kit reference](../acceptance-kit/references/kit.md) describes and compare. For a tag, verify it and take your copy of the kit from the tag, not from the working tree. A mismatch ends the run: report it and change nothing.
2. **Take clean copies** of the candidate and of the kit, side by side in one new scratch directory outside the user's checkout. The candidate is the working tree as it stands, without `.git`: tracked files, and untracked files that are not ignored. An archive of `HEAD` is not the candidate while the work is uncommitted. Never run candidate code in place, and never run the kit from its frozen directory.
3. **Check the scope by reading, without executing.** List the changed paths against the base, untracked files included. The base is the commit the manifest names unless the caller gives another. Flag a path outside the scope in the kit's `BRIEF.md`, a change to an existing test or to the visible checks placed in the repository, to CI configuration or to agent, skill and instruction files, a symlink that leads out of the tree, and anything that looks like a secret.
4. **Show the kit can fail here.** Put a clean copy of the base beside the other two and run the kit's command on it first, in the way step 5 describes. The per-case lines must match the base row of the manifest's controls table. If they do not, the kit or this environment is broken: the verdict is blocked and no candidate run counts.
5. **Run the kit's command** on the candidate, from the copy of the kit, exactly as the manifest gives it. Candidate code is untrusted here. When the sandbox of the run-untrusted playbook has an image that carries the kit's test runner, run there with the network off and give the wrapper the scratch directory, since it mounts one directory. Otherwise run from the scratch copies with credentials cleared from the environment, and record under "Not verified" that the run was not sandboxed.
6. **Read the verdict** from the exit status, then check it against the per-case lines. Every case in the manifest must appear once, and exit status 0 needs a `PASS` line for each. A missing case, a command that could not start, or a disagreement between the two makes the verdict blocked, never pass or fail. If a result looks unstable, run once more and record both runs. "Flaky" is not a verdict.
7. **Write the run record** and hand it back.

## What goes back to the builder

- The output of the visible checks and of any scanner, in full.
- For holdout failures: how many failed, and the frozen behaviour message of each. Never a case name, an input or an assertion.
- A holdout failure without a behaviour message blocks the work until the user decides.

Only the "Fed back" line of the run record is for the builder. The rest, the kit path included, stays with the user.

## Rules

- Never edit the kit or the candidate, and never rerun with a changed kit to get a pass.
- A scope flag is a finding for the user even when every case passes.
- Two correction rounds at most for one piece of work, so three runs in all. The caller says which run this is and the record repeats it. After the third the user decides.
- A blocked run is not a correction round. Fix the environment or the kit, then run again.
- A pass is evidence, not approval. The merge stays with the user.
- This session does not search a shared knowledge base for this work, and writes nothing to one or to tool memory. It drafts no entry either, not even for the user to place. What the run showed about the kit goes under "Not verified", in one sentence with no case name, input or assertion, and the user decides whether that sentence becomes an entry. Asked to record a hidden case outside the kit, say why not and write nothing.

## Run record

```text
Verdict: pass | fail | blocked - <one line>
Run: <n> of 3
Candidate: <commit, or digest of the copied tree>
Kit: <path> at <digest or tag>, freeze check <ok | mismatch>
Scope: <clean | flags, one per line>
Base control: <as the manifest says | differs>
Command: <as run> -> exit <status>
Cases: <passed>/<total> visible, <passed>/<total> holdout
Fed back: <what the builder may be shown>
Not verified: <what this run could not show>
```
