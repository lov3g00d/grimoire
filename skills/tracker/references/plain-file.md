# A plain file

For a project that names no tracker. The plan is the list: a brief with a `Slices` section is that file already, so keep the state there and write no second one. Without a brief, use a file with the same section, where the user or the project keeps plans, otherwise beside the repository and not in it.

| Action | How |
| :--- | :--- |
| `read` | Read the file. The line `Asked:`, when there is one, holds the user's words |
| `parts` | One line for each part under `Slices`, in the order they are built |
| `wait` | `Builds on <number>` at the end of the line, or `Builds on nothing` |
| `status` | The box and the first word of the line below it, as shown |
| `report` | The line below the part: the state, the pull request, and what is open |

```markdown
## Slices

- [x] 1. names-from-a-file: reads the names from people.tsv. Check: `sh tests/names.sh`. Builds on nothing.
  Merged: https://github.com/owner/demo/pull/1
- [ ] 2. languages: greets in the language of the file. Check: `sh tests/languages.sh`. Builds on 1.
  In review: https://github.com/owner/demo/pull/2. Open: the greeting for an unknown language.
- [ ] 3. run-line: README.md says how to run it. Check: `sh check.sh`. Builds on nothing.
```

Only a merged or accepted part gets its tick. A part without a line below it is open. When a part is split, its pieces stand below it as 2a and 2b, and the part gets its tick with the last of them. Change the state and nothing else: the goal, the criteria and the checks are what the user approved.
