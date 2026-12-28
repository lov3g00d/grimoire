# Kit layout, manifest and receipt

## Layout

```text
<kit>/
├── BRIEF.md     the approved brief, copied in when the kit is written
├── kit.md       the manifest: slice, command, criteria, behaviour messages, controls
├── visible/     checks that are copied into the repository for the builder
├── holdout/     hidden cases
└── controls/    the reference and the faulty variants, as patches or trees
```

Keep it this small. The cases are files for the repository's own test runner. What a kit adds is the one command that runs them and prints a line per case. It needs a harness of its own only when the repository has no test runner at all.

The kit receipt and the run records are files beside the kit directory, never in it: `<kit>.receipt.md` and `<kit>.run-<n>.md`. A file inside the kit would change its digest. The record of a blocked run is `<kit>.run-<n>-blocked.md`, with the number of the run it stood in for, so it is never counted as a run.

## Manifest

`kit.md` is what a person or a later session reads to run the kit without opening the cases.

```markdown
# Kit: <title of the brief>

Brief: BRIEF.md
Slice: <name of the slice, or "whole brief">
Base: <commit the kit was written against>
Run: `<one command, run from a copy of the kit directory, taking the candidate path>`
Visible: `<the command that runs the visible checks alone, once they are in the repository>`
Calibrated in: <interpreter and tool versions, and the sandbox the controls ran in, or "no sandbox">
Load: <cases at a time, the cap on each tool's own threads, and how long a run took>
Exit status 0 when every case passes. One line per case on stdout: `PASS <id>` or `FAIL <id>`.

## Criteria

| # | Criterion | Cases | Where |
| :- | :- | :- | :- |
| 1 | <criterion from the brief, in its words> | <case ids> | visible, holdout, or owner checks by hand |

## Behaviour messages

| Case | Shown to the builder when it fails |
| :- | :- |
| <holdout case id> | <one sentence about the behaviour, with no input and no assertion> |

## Controls

| Control | Expected | Observed |
| :- | :- | :- |
| base | fails <ids>, passes <ids> | |
| reference | passes all | |
| faulty-<criterion> | fails <id> only | |

## Known weaknesses

<what this kit cannot show: criteria left to the owner, missing controls, surviving mutants>
```

## Load

On Linux with systemd, a kit runs in a group of its own with a hard limit and a low priority. `400%` is four cores: use a quarter of what `nproc` prints. The limit covers everything the command starts. Never put it on the terminal or the session, which would freeze along with the kit.

```sh
systemd-run --user --scope -q -p CPUQuota=400% -p CPUWeight=20 <the command>
```

`Run:` in the manifest is the plain command, so that the kit also works where systemd is missing. The limit goes under `Load:`, and time limits in the cases have to hold under it.

The kit's command takes the ids of single cases as an option, so that a fix can be checked without the full set.

## Freezing

Record the freeze where the builder cannot change it: on the ticket, or with the user. Whoever runs the kit later takes the recorded value from the user. The receipt beside the kit also holds it, as a fallback that catches an accident and not tampering. The value never comes from inside the kit directory.

- A kit kept in a git repository of its own is frozen by a commit, and the recorded value is the full commit id. A tag name can be moved, so a tag counts only when it is signed and `git tag -v` verifies it. A run takes its copy of the kit from that commit, not from the working tree.
- Otherwise use a digest of everything in the kit, taken from the kit directory:

```sh
find . \( -type f -o -type l \) -print0 | LC_ALL=C sort -z | xargs -0 sha256sum | sha256sum | cut -d' ' -f1
```

Where `sha256sum` is missing, as on older macOS, put `shasum -a 256` in both places. The two give the same value. The command needs a POSIX shell, which on Windows comes with Git for Windows. The result is 64 hexadecimal characters. Anything else, an empty line included, means the command failed: stop and say so. Do not compare it. A message on standard error means the same, even when a digest is printed.

A test runner leaves caches behind, and one stray file changes the digest. That is why a kit is always run from a copy. A file manager does the same when it drops a `.DS_Store` or a thumbnail file into the directory, so do not open a frozen kit in a file manager, not even to copy `visible/` out. Copy it from a shell: `cp -R <kit>/visible/. <path in the repository>`. The `/.` copies what is in the folder, so a second run cannot put a `visible` folder inside the first. The git form does not have this problem.

The same command, run in a copy of a candidate without its `.git` directory, identifies a candidate that has no commit.

## Clean copies

A run works on copies, side by side in one new scratch directory outside the user's checkout. This takes the candidate as it stands, tracked files and untracked files that are not ignored, and leaves `.git`, ignored files and build output behind:

```sh
mkdir -p <scratch>/candidate <scratch>/base
git -C <candidate> ls-files -co --exclude-standard -z | tar -C <candidate> --null -T - -cf - | tar -xf - -C <scratch>/candidate
```

The first `tar` names each tracked file that the working tree deleted and exits non-zero, while the pipeline as a whole exits 0. Such a line is expected: the copy leaves the file out, as the candidate does. Any other `tar` error is a failed copy. Take the base with `git -C <candidate> archive <base> | tar -xf - -C <scratch>/base`. Take the kit with a plain recursive copy, or with `git archive` from its commit when it is frozen by one. Delete the scratch directory when the run is over. It holds copies of the hidden cases.

## Kit receipt

```text
Result: kit frozen | kit not finished - <one line>
Kit: <path>
Slice: <name of the slice, or "whole brief">
Frozen as: <digest or commit id>
Hand over: cp -R <kit>/visible/. <path in the repository>, run with <command>
Criteria: <n> with a case, <m> left to the owner, <k> not placed
Controls: base <as expected | not>, reference <as expected | none>, faulty <x of y as expected>
Weaknesses: <what the kit cannot show>
```
