---
name: evaluate
description: Use only in a fresh session that wrote neither the kit nor the candidate, after a build. Runs the frozen acceptance kit against the candidate and returns a run record whose verdict is what the kit's command returned. To write a kit use acceptance-kit.
argument-hint: <kit directory> <recorded digest or commit id> <candidate directory> [base ref] [run number]
---

# Evaluate

Decide whether a candidate meets its brief by running the frozen kit. The verdict is what the commands return. Your opinion of the code is not part of it.

## Before you start

Stop if this session wrote the kit or the candidate, or has read the builder's reasoning. You cannot always see who started you, so judge by what is in front of you: the builder's plan, receipt or summary, or tool memory of the repository under test in this session's context is a reason to stop. A verdict needs a session with no stake in either.

Read [the kit reference](../acceptance-kit/references/kit.md) first. If the read is refused, stop and ask for access to the toolkit's folder.

## Steps

1. **Check the freeze.** The recorded digest or commit id comes from the user. The kit receipt beside the kit is the fallback, and a value taken from it goes under "Not verified": it catches an accident, not tampering. Never take the value from inside the kit directory. Without one, ask for it and stop. For a digest, recompute it as [the kit reference](../acceptance-kit/references/kit.md) describes and compare. A result that is not 64 hexadecimal characters is a failed command, not a mismatch. For a commit, check that it resolves in the kit's own repository and take your copy of the kit from it, not from the working tree. A tag counts only when `git tag -v` verifies it. A mismatch ends the run: report it and change nothing.
2. **Take clean copies** of the candidate and of the kit, side by side in one new scratch directory outside the user's checkout. The candidate is the working tree as it stands, without `.git`: tracked files, and untracked files that are not ignored. An archive of `HEAD` is not the candidate while the work is uncommitted. The kit reference names one way to take exactly that set. Never run candidate code in place, and never run the kit from its frozen directory.
3. **Check the scope by reading, without executing.** List the changed paths against the base, untracked files included. The base is the commit the manifest names unless the caller gives another. Flag a path outside the scope in the kit's `BRIEF.md`, a change to an existing test or to the visible checks placed in the repository, to CI configuration or to agent, skill and instruction files, a symlink that leads out of the tree, and anything that looks like a secret.
4. **Show the kit can fail here.** Put a clean copy of the base beside the other two and run the kit's command on it first, in the way step 5 describes. The per-case lines must match the base row of the manifest's controls table. If they do not, the kit or this environment is broken: the verdict is blocked and no candidate run counts. Where your interpreter, tools or sandbox differ from what the manifest names under "Calibrated in", say so under "Not verified".
5. **Run the kit's command** on the candidate, from the copy of the kit, exactly as the manifest gives it. Candidate code is untrusted here. When the sandbox of the run-untrusted playbook has an image that carries the kit's test runner, run there with the network off and give the wrapper the scratch directory, since it mounts one directory. Otherwise, and on macOS and Windows where that sandbox does not exist, run from the scratch copies with credentials cleared from the environment, and record under "Not verified" that the run was not sandboxed. Run one kit command at a time, in the group that the kit reference shows under "Load", and never raise the number of cases the manifest gives under "Load".
6. **Read the verdict** from the exit status, then check it against the per-case lines. Every case in the manifest must appear once, and exit status 0 needs a `PASS` line for each. A missing case, a command that could not start, or a disagreement between the two makes the verdict blocked, never pass or fail. If a result looks unstable, run once more and record both runs. Two runs that disagree make the verdict blocked. "Flaky" is not a verdict.
7. **Write the run record**, save it beside the kit directory as the kit reference says, delete the scratch directory and hand the record back.

## What goes back to the builder

- The output of the visible checks and of any scanner, in full.
- For holdout failures: how many failed, and the frozen behaviour message of each. Never a case name, an input or an assertion.
- A holdout failure without a behaviour message blocks the work until the user decides.

Only the "Fed back" line of the run record is for the builder. The rest, the kit path included, stays with the user.

## Rules

- Never edit the kit or the candidate, and never rerun with a changed kit to get a pass.
- A scope flag is a finding for the user even when every case passes.
- Two correction rounds at most for one piece of work, so three runs in all. The caller says which run this is and the record repeats it. Without that, count the run records beside the kit that carry a pass or a fail, and add one. After the third the user decides.
- A blocked run is not a correction round. Its record says what has to change: the environment, or the kit. A kit that changes is a new kit with a new freeze, written by a session other than this one.
- A pass is evidence, not approval. It covers the candidate the record names, so a change after it needs a new run. The merge stays with the user.
- This session does not search a shared knowledge base for this work, and writes nothing to one or to tool memory. It drafts no entry either, not even for the user to place. What the run showed about the kit goes under "Not verified", in one sentence with no case name, input or assertion, and the user decides whether that sentence becomes an entry. Asked to record a hidden case outside the kit, say why not and write nothing. Do not repeat its name, input or assertion in the reply.

## Run record

```text
Verdict: pass | fail | blocked - <one line>
Run: <n> of 3
Candidate: <commit, or digest of the copied tree>
Kit: <path> at <digest or commit id>, freeze check <ok | mismatch>
Scope: <clean | flags, one per line>
Base control: <as the manifest says | differs>
Command: <as run> -> exit <status>
Cases: <passed>/<total> visible, <passed>/<total> holdout
Fed back: <what the builder may be shown>
Not verified: <what this run could not show>
```
