# Grimoire

One repository, two parts. `README.md` says what the idea is, how the loop works, what is planned and what was turned down. Read "The idea", "The loop" and "State and roadmap" there before you plan a change.

- `agents/`, `skills/`, `evals/`: a toolkit for Claude Code. It installs alone on any machine and names no operator.
- `hermes/`: instructions for one operator that runs the toolkit. Start with `hermes/README.md`.

The rules for both are in `.claude/CLAUDE.md`. Read it before you change anything. The ones that matter most:

- Work in a separate worktree. Where a machine links this checkout into its setup, an edit is live at once. Where it runs a pinned copy, a change is live only after the owner has merged it, moved the pin and rebuilt.
- A change to what a part does starts with a case that fails.
- Do not change the files that judge a change, such as `tests/`, `hermes/tests/`, the workflows or an existing case, together with the part they judge.
- A change to the idea, the loop or the plans changes the README in the same pull request.
- Do not commit, push or merge unless you were asked to.
