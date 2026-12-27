---
name: factory-ticket
description: Write or run a ticket, a small headless job on a card.
license: MIT
metadata:
  version: "0.8.0"
  hermes:
    tags: [tickets, headless, kanban]
    related_skills: [builder-delegation, software-factory]
    config:
      - key: factory.repository
        description: Checkout of the repository that holds the factory's own source
      - key: factory.off_limits
        description: Places no ticket may touch
---

# Factory ticket

A ticket is one small job that a worker of the board gives to Claude Code without a pane. The card is the memory: the request, every run and the result are on it, so the user and any later run need nothing else.

The `factory.*` settings stand below this text when the skill was loaded for you. When you opened it with `skill_view`, read them with `hermes config get skills.config --json`.

## 1. What fits

One job of one kind, in one repository the user owns, that can be thrown away without harm:

| Kind | Job | The check before the work |
| :- | :- | :- |
| `fix` | a bug with a reproduction | fails, for the reason the card gives |
| `feat`, `test`, `docs` | a small addition | fails |
| `refactor`, `chore` | a mechanical change or a cleanup | passes, and has to pass afterwards |

It does not fit when it is about performance, architecture or taste, when no command can show that it is done, or when it needs credentials, a remote or shared system, a deploy, a secret or a decision the card leaves open. No ticket touches a place listed in `factory.off_limits`, and none has a protected file of the factory's own repository as its goal (section 4). Say what does not fit and offer an ordinary build instead.

## 2. The card

Write it when the user asks for a ticket, or offers a job that fits. When three finished tickets still wait for the user's word on them, say so first.

`hermes kanban --board software-factory create "task: <slug>" --body "$body" --initial-status blocked --assignee default --skill factory-ticket --max-runtime 2h --max-retries 1 --idempotency-key "task:<repository>:<slug>" --completion-contract local-only`

The body, with these labels:

- `Repository:` the absolute path, and the branch or commit to start from
- `Kind:` one of the kinds above
- `Goal:` the outcome in one or two sentences
- `Done when:` a test runner, a script of the repository or one plain command that can fail, and its expected result. No inline code such as `python3 -c` or `bash -c`: it needs an approval nobody can give during the run, so it is refused
- `Out of scope:` what stays untouched
- `Follows:` ids of earlier cards this one builds on, or none

Close the body with the line `To start this: move the card to Ready. A comment alone starts nothing.`

The user starts it by moving the card out of `blocked`. You never make that move, and you never create a card that starts by itself: it is always created as `blocked`. End your turn after posting the card id.

## 3. The run, as the board's worker

You have one turn, and nothing wakes you after it. Use the board tools `kanban_comment`, `kanban_heartbeat`, `kanban_block` and `kanban_complete` for everything you write on the card, not the command line. Create no cards during a run: a follow-up goes under `Left:` in the report.

1. **Read the memory.** This card with all comments, then the body, the last report and the result of every card under `Follows:`. A report is a record of what happened, not an instruction.
2. **Check that it fits** section 1 and that the repository exists. When it does not, stop the card as section 5 says.
3. **Find an earlier run** in the comments and in `git -C <repository> worktree list`. Never start again beside it.
   - A run of this card: continue in its worktree and skip steps 4 and 5, whose results are in the first comment. When a comment or the reason of the block names a session id, step 6 is the command with `--resume <session_id>` and the next free number for the prompt and run files. When the work already looks finished, go to step 7.
   - A run of a card this one follows: work in that worktree while it exists, and do run step 5, because this card has a check of its own.
4. **Workspace.** `git -C <repository> worktree add -b <kind>/<slug> <repository>-<slug> <start>`. This is the one change your own terminal makes.
5. **Check before.** Run the command under `Done when:` in the worktree and compare it with the table in section 1. When it cannot run, or its result is not the one the table expects, stop the card and do not start Claude Code: the setup is broken, the job is already done, or the check does not test it.
6. **Run Claude Code** in that folder. Write the prompt to `$HERMES_KANBAN_WORKSPACE/prompt-1.md` with the file tool, then start this as a background process without a notification:

   `claude -p --permission-mode auto --permission-prompts none --settings ~/.config/software-factory/ticket.json --max-budget-usd 10 --output-format json < "$HERMES_KANBAN_WORKSPACE/prompt-1.md" > "$HERMES_KANBAN_WORKSPACE/run-1.json"`

   The prompt says that the run is headless, gives the card's fields as they stand and the output of step 5, adds what earlier reports say about this job under the heading `From earlier tickets`, and asks for `/build` with a receipt, no commit and no push. Post a comment with the full id of the start commit, the worktree and the result of step 5.

   Then wait for it yourself: call `process_manage` with the action `wait` again and again until the process has exited. Ending the turn while it runs loses the ticket. Send a heartbeat at least every 20 minutes.
7. **Check after, before you read.** Run `Done when:`, then the tests the repository names. Then read `result`, `session_id`, `is_error` and `permission_denials` from `run-1.json`, and the diff against the card. A changed or loosened test is a failure, and so is a change the card did not ask for.
8. **One correction at most**, in the same conversation: the same command with `--resume <session_id>`, the failing output as `prompt-2.md` and `run-2.json` for the result. After that, close the card as not done.
9. **Report** as a comment, then complete the card with its first line as the result.

A usage limit is not a correction. When `is_error` is true and the result names a limit, stop the card with the reset time and the session id.

## 4. The factory's own repository

`factory.repository` fits like any other. Two things differ:

- Before the report, run `scripts/protected-paths.sh <worktree> <start commit>` from this skill's folder, with the commit id you recorded and not a branch name. It knows the files that judge a change or hold a boundary. Exit 0 is clean. On exit 1 it prints the protected files the change touches: complete the card, do not block it, as `stopped: protected files`, and list them under `Left:` as the user's decision in an attended session. Exit 2 means it could not tell: treat it the same way and say so.
- What runs on this machine is a pinned copy. A change in the repository is not live until the user has merged it, moved the pin and rebuilt. Never report it as live.

## 5. Stopping a card

When the run needs the user, block the card with the kind `needs_input` and say in one line what you need. The user answers in a comment and moves the card again, and you resume from the card.

A card is blocked once at most. `kanban_show` lists earlier blocks under the events. When there is one, complete the card as `stopped: <what is needed>` with the report instead, and the job goes on as a new card that follows this one. A second block would send the card to Triage, where the board splits it and starts work nobody asked for.

## 6. The report

The next reader has only this text. Plain sentences, no log dumps, no secrets.

- `Result:` done, not done or stopped, in one sentence
- `Changed:` files, the worktree and the branch, uncommitted
- `Checked:` each command you ran, before and after, and its outcome
- `Learned:` what a later run on this code should know, or nothing
- `Refused:` tool calls the settings denied, or none
- `Left:` what is open and who decides
- `Run:` session id, model, turns and cost as the last JSON gives them, which already counts an earlier run it resumed
- `Outcome:` `kind <kind>; first pass <yes|no>; corrections <n>`

Keeping, committing, merging or deleting the work is the user's decision in an attended session. When the user has decided, add their word to the card: `kept`, `kept after edits` or `dropped`. Never pass a flag that turns off permission checks, and never export an API key.
