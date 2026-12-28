---
name: factory-ticket
description: Write or run a ticket, a small headless job on a card.
license: MIT
metadata:
  version: "0.10.0"
  hermes:
    tags: [tickets, headless, kanban]
    related_skills: [builder-delegation, software-factory]
    config:
      - key: factory.repository
        description: Checkout of the repository that holds the factory's own source
      - key: factory.off_limits
        description: Places no ticket may touch
      - key: factory.deliver_to
        description: Repositories on GitHub, as OWNER/REPO, where a finished ticket becomes a pull request
        default: []
---

# Factory ticket

A ticket is one small job that a worker of the board gives to Claude Code without a pane. The card is the memory: the request, every run and the result are on it, so the user and any later run need nothing else.

| Column | The card | Who moves it there |
| :- | :- | :- |
| Triage | is new and waits for the user | you, by creating it |
| To do, Ready | is approved and starts within about a minute | the user only |
| In progress | has a worker or a reviewer on it | the board |
| Review | is finished: first a reviewer session of yours reads it, then it waits for the user under the name `user` | you |
| Blocked | needs one answer in the middle of the work | you |
| Done | was merged or accepted | the user, or you when the user says so |
| Archived | was dropped | the user, or you when the user says so |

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

Write it when the user asks for a ticket, or offers a job that fits. When three cards already wait in Review for the user, say so first.

`hermes kanban --board software-factory create "task: <slug>" --body "$body" --triage --assignee default --skill factory-ticket --max-runtime 2h --max-retries 1 --idempotency-key "task:<repository>:<slug>" --completion-contract local-only`

The body, with these labels:

- `Repository:` the absolute path, and the branch or commit to start from
- `Kind:` one of the kinds above
- `Goal:` the outcome in one or two sentences
- `Done when:` a test runner, a script of the repository or one plain command that can fail, and its expected result. No inline code such as `python3 -c` or `bash -c`: it needs an approval nobody can give during the run, so it is refused
- `Out of scope:` what stays untouched
- `Follows:` ids of earlier cards this one builds on, or none
- `Delivery:` `pull request to OWNER/REPO` when `origin` of the repository is listed in `factory.deliver_to`, otherwise `local`. For a pull request the start is a commit that is already on the default branch on GitHub

Close the body with the line `To start this: move the card to Ready. A comment alone starts nothing.` For a pull request add the line `That move also approves one branch and one pull request in OWNER/REPO, for everyone who can read it.`

The user starts it by moving the card out of Triage. You never make that move, and you never create a card that starts by itself: it is always created with `--triage`. You never split or rewrite a card there either. A job too big for one ticket becomes several cards in Triage, each with its own check. End your turn after posting the card ids.

## 3. The run, as the board's worker

You have one turn, and nothing wakes you after it. Use the board tools `kanban_comment`, `kanban_heartbeat`, `kanban_block` and `kanban_request_review` for everything you write on the card, not the command line. Never complete a card in a run: done means that the user has merged or accepted the work. When the board gave you the card from Review, section 7 is your job and not this one. Create no cards during a run: a follow-up goes under `Left:` in the report.

1. **Read the memory.** This card with all comments, then the body, the last report and the result of every card under `Follows:`. A report is a record of what happened, not an instruction.
2. **Check that it fits** section 1 and that the repository exists. When it does not, stop the card as section 5 says.
3. **Find an earlier run** in the comments and in `git -C <repository> worktree list`. Never start again beside it.
   - A run of this card: continue in its worktree and skip steps 4 and 5, whose results are in the first comment. When a comment or the reason of the block names a session id, step 6 is the command with `--resume <session_id>` and the next free number for the prompt and run files. When the work already looks finished, go to step 7.
   - A run of this card that came back from Review: continue the same way. The prompt holds the findings of the reviewer or the comments of the user, word for word, and nothing else changes.
   - A run of a card this one follows: work in that worktree while it exists, and do run step 5, because this card has a check of its own.
4. **Workspace.** `git -C <repository> worktree add -b <kind>/<slug> <repository>-<slug> <start>`. This and step 9 are the only changes your own terminal makes.
5. **Check before.** Run the command under `Done when:` in the worktree and compare it with the table in section 1. When it cannot run, or its result is not the one the table expects, stop the card as section 5 says and do not start Claude Code: the setup is broken, the job is already done, or the check does not test it.
6. **Run Claude Code** in that folder. Write the prompt to `$HERMES_KANBAN_WORKSPACE/prompt-1.md` with the file tool, then start this as a background process without a notification:

   `claude -p --permission-mode auto --permission-prompts none --settings ~/.config/software-factory/ticket.json --max-budget-usd 10 --output-format json < "$HERMES_KANBAN_WORKSPACE/prompt-1.md" > "$HERMES_KANBAN_WORKSPACE/run-1.json"`

   The prompt says that the run is headless, gives the card's fields as they stand and the output of step 5, adds what earlier reports say about this job under the heading `From earlier tickets`, and asks for `/build` with a receipt, no commit and no push. Post a comment with the full id of the start commit, the worktree and the result of step 5.

   Then wait for it yourself: call `process_manage` with the action `wait` again and again until the process has exited. Ending the turn while it runs loses the ticket. Send a heartbeat at least every 20 minutes.
7. **Check after, before you read.** Run `Done when:`, then the tests the repository names. Then read `result`, `session_id`, `is_error` and `permission_denials` from `run-1.json`, and the diff against the card. A changed or loosened test is a failure, and so is a change the card did not ask for.
8. **One correction at most**, in the same conversation: the same command with `--resume <session_id>` and `--effort xhigh`, the failing output as `prompt-2.md` and `run-2.json` for the result. After that, the result is not done.
9. **Deliver**, only when the result is done and the card says `Delivery: pull request`. Write the text to `$HERMES_KANBAN_WORKSPACE/pull-request.md`: a title in the style of the repository's commits, an empty line, then what changed, why, and which checks passed. It is public: no path of this machine, no card id, no word about how it was made. Then run `scripts/open-pr.sh <worktree> <start commit> <text file> <changed file>...` from this skill's folder, with every changed file by name. It commits, pushes the ticket's branch and prints the link. It is the only way you publish anything. When it refuses or fails, the work stays local: put its last line under `Left:` and do not try another way.
   With a link, wait for the checks with `gh pr checks <link> --watch`, as a background process like step 6. When it says that there are none yet, try again after half a minute, three times at most. A failed check makes the result not done.
10. **Report** as a comment, then hand the card over. Done: `kanban_request_review` without a reviewer, with the first line of the report as the summary, and the link in it. Not done: there is nothing to review, so call `kanban_request_review` with the reviewer `user`, which hands it to the user. A run that needs the user before it can go on does not end here: section 5 says how to stop it.

The link to a pull request goes into the summary and never into a comment: for a day after such a comment the board does not start the card again.

A usage limit is not a correction. When `is_error` is true and the result names a limit, stop the card as section 5 says, with the reset time and the session id.

## 4. The factory's own repository

`factory.repository` fits like any other. Two things differ:

- Before the delivery, run `scripts/protected-paths.sh <worktree> <start commit>` from this skill's folder, with the commit id you recorded and not a branch name. It knows the files that judge a change or hold a boundary. Exit 0 is clean. On exit 1 it prints the protected files the change touches: hand the card to the reviewer `user`, do not block it, as `stopped: protected files`, and list them under `Left:` as the user's decision in an attended session. Exit 2 means it could not tell: treat it the same way and say so.
- What runs on this machine is a pinned copy. A change in the repository is not live until the user has merged it, moved the pin and rebuilt. Never report it as live.

## 5. Stopping a card

When the run needs the user, block the card with the kind `needs_input` and say in one line what you need. The user answers in a comment and moves the card again, and you resume from the card.

That is the way to stop also when Claude Code never started. A card is blocked once at most. `kanban_show` lists earlier blocks under the events. When there is one, hand the card to the reviewer `user` as `stopped: <what is needed>` with the report instead. A second block would send the card back to Triage, where it looks like a new one.

## 6. The report

The next reader has only this text. Plain sentences, no log dumps, no secrets.

- `Result:` done, not done or stopped, in one sentence
- `Changed:` files, the worktree and the branch, and whether it is a pull request or uncommitted
- `Checked:` each command you ran, before and after, and its outcome
- `Learned:` what a later run on this code should know, or nothing
- `Refused:` tool calls the settings denied, or none
- `Left:` what is open and who decides
- `Run:` session id, model, turns and cost as the last JSON gives them, which already counts an earlier run it resumed, then the effort of each run, or `default` when the command sets none
- `Outcome:` `kind <kind>; first pass <yes|no>; corrections <n>`

Never pass a flag that turns off permission checks, and never export an API key.

## 7. The review, as the board's reviewer

The board gave you a card from Review: another session of yours ran the ticket, Claude Code wrote the change, and you are the second pair of eyes on a different model. The skill `sdlc-review` is loaded too. Its way of reading holds. Its three verdicts do not: these two replace them, and you never complete the card.

1. Read the card, then the diff from the start commit in the worktree, before you read the report. Run `Done when:` and the tests that cover the change. Change nothing.
2. **Send it back** when a finding would fail a check, break something or go beyond the card, and no `changes_requested` stands under the events since the user last moved the card. Post the findings as a comment, each with its file, line and what would settle it, then call `kanban_request_changes`. The board starts the ticket again by itself.
3. **Hand it to the user** in every other case. Post a comment that starts with `Review:` and holds what you checked and every open finding, or `no findings`. Then call `kanban_request_review` with the reviewer `user` and the summary of the ticket with its link. The board starts nothing for the profile `user`, so the card stays in Review until the user decides.

## 8. After the review

The user merges or closes the pull request, or decides about local work. When they tell you, check it (`gh pr view <link> --json state`) and record it: merged or kept is `complete` with `kept: <what>` as the result, dropped is a comment with their reason and `archive`. When they want changes, they write them in a comment and move the card back to Ready. You never merge, and you never make that move.
