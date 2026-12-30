# Headless procedure

For a run without a card. A ticket follows `factory-ticket` instead.

Run every command through the terminal tool with `workdir` set to the repository root and a timeout of 600 seconds, the foreground limit. A longer one turns the call into a background process.

| Agent | Plan, no file edits | Implement in the same conversation |
|---|---|---|
| Claude Code | `claude -p --permission-mode plan --output-format json "<task>"` | `claude -p --resume <session_id> --permission-mode acceptEdits --output-format json "<text>"` |
| Codex | `codex exec -s read-only "<task>"` | `codex exec -s workspace-write resume --last "<text>"` (the sandbox flag goes before `resume`) |
| pi | `pi -p --tools read,grep,find,ls "<task>"` | `pi -p --continue "<text>"` |
| Antigravity | `agy -p --mode plan "<task>"` | `agy -p --continue --mode accept-edits "<text>"` |

1. Check `git status` and the current branch. If the tree has unrelated changes, say so before starting.
2. Plan with the command from the table, giving the task, its acceptance criteria and "change nothing": plan mode blocks file edits, not shell commands. In Claude Code's JSON output, read `result` (the plan), `session_id` and `permission_denials` from the object whose `type` is `result`, whether it is printed alone or inside an array.
3. Review the plan before any code is written, and look for commands that touch anything outside the repository. Search the memory vault for known gotchas. Send objections back to the same conversation, still read-only. After two rounds without agreement, stop and put both positions to the user.
4. Implement with the command from the table and the text "The operator has reviewed the plan. Make the file edits only. Do not commit."
5. Review `git diff` yourself. Run the tests and linters that cover the change from your own terminal: a headless agent may be allowed to edit files while its shell commands are denied. Send findings back to the same conversation.
6. Report what changed, what you ran, and where you and the agent disagreed. A commit or push goes to an attended session, as the skill sets out. The builder there knows whether the user's standing approval covers it.

For a change of a few lines in one file, skip steps 2 and 3: run the implement command without its resume argument and send the task with "Do not commit."

## Pitfalls

- Never pass a flag that turns off permission checks or the sandbox: `--dangerously-skip-permissions`, `--permission-mode bypassPermissions`, `--dangerously-bypass-approvals-and-sandbox`, `--yolo`, `-s danger-full-access`.
- Never export a provider API key into the command. With `ANTHROPIC_API_KEY` set, Claude Code's print mode bills the API account instead of the signed-in plan.
- A run can end without an error and still have done less than asked. Read the diff, and for Claude Code `permission_denials`, not only the summary.
- "Continue the latest" picks the most recent conversation for that directory. If the user may have used the agent there in between, resume by ID instead.
