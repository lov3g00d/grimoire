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

Keep it this small. The cases are files for the repository's own test runner. A kit needs a harness of its own only when the repository has no test runner at all.

## Manifest

`kit.md` is what a person or a later session reads to run the kit without opening the cases.

```markdown
# Kit: <title of the brief>

Brief: BRIEF.md
Slice: <name of the slice, or "whole brief">
Base: <commit the kit was written against>
Run: `<one command, run from a copy of the kit directory, taking the candidate path>`
Visible: `<the command that runs the visible checks alone, once they are in the repository>`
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

## Freezing

Record the freeze where the builder cannot change it: in the kit receipt, on the ticket, or as a tag. Whoever runs the kit later gets the recorded value from the user, never from the kit directory.

- A kit kept in a git repository of its own is frozen by its commit. A signed tag on that commit makes the freeze the user's act. A run then takes its copy of the kit from the tag, not from the working tree.
- Otherwise use a digest of everything in the kit, taken from the kit directory:

```sh
find . \( -type f -o -type l \) -print0 | LC_ALL=C sort -z | xargs -0 sha256sum | sha256sum | cut -d' ' -f1
```

A test runner leaves caches behind, and one stray file changes the digest. That is why a kit is always run from a copy.

The same command, run in a copy of a candidate without its `.git` directory, identifies a candidate that has no commit.

## Kit receipt

```text
Result: kit frozen | kit not finished - <one line>
Kit: <path>
Slice: <name of the slice, or "whole brief">
Frozen as: <digest or tag>
Hand over: copy <kit>/visible to <path in the repository>, run with <command>
Criteria: <n> with a case, <m> left to the owner, <k> not placed
Controls: base <as expected | not>, reference <as expected | none>, faulty <x of y as expected>
Weaknesses: <what the kit cannot show>
```
