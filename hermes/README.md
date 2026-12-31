# The operator

Instructions for a [Hermes](https://github.com/NousResearch/hermes-agent) agent that runs the seats and playbooks of this repository in order. That makes a small software factory: you talk to Hermes, Hermes turns the request into a clear prompt, starts Claude Code, checks the result and keeps the record. The thinking is Claude Code's, technical questions included. Hermes writes no code and approves nothing.

This part is optional. The Claude Code part neither needs it nor mentions it, and a plugin install ignores this folder.

## The loop

Every change runs through one loop: look whether it was done before, prepare, build, check, deliver. You ask at the start and merge at the end. Hermes picks the forks from the job itself, and you can name one:

| Fork | When | You can say | Skill |
| :--- | :--- | :--- | :--- |
| On a card, in the background | a change in a repository of your own, when a command can show that it is done | "do this in the background", "make a ticket for ..." | `factory-ticket` |
| In a pane | you want to talk or watch, Claude Code already works there, or the job does not fit a card | "in a pane" | `builder-delegation` |
| A plan first | a job too big for one change. You approve the plan once, then each part gets a card of its own, and one that builds on another waits for its merge | "make a plan first" | `builder-delegation` |
| With hidden tests | a revert would not undo a mistake, such as lost data or a message that is out | "factory mode" | `software-factory` |
| On the factory itself | you want it to get better | "start an improvement round" | `factory-improvement` |

A security check comes on top when a change touches a login, a secret, a permission, money or input from outside. When the last part of a plan is merged, Hermes runs the checks of all parts together.

A question, a review or a design is no loop. It goes to Claude Code as one prompt, and you get its answer.

`herdr-agent-relay` is how Hermes opens and prompts the panes, in [Herdr](https://github.com/herdrdev/herdr).

The first two differ only in where the work runs: the same Claude Code, prompt, rules and check. In both, Claude Code delivers a change as far as the standing approval in your own Claude Code instructions goes. Without one it leaves the change uncommitted. With hidden tests nothing is committed before they have passed. An improvement round ends with local commits on its own branch, whatever the standing approval says.

Cards and improvement rounds run on the board. **A change you ask for in a chat at your machine starts by itself.** One you ask for through a messaging platform waits in Blocked, because Hermes cannot tell a forwarded text from your own words there, and so does one where your words leave open whether it should start now. You release it with `/kanban unblock <id> --reason "go"`. Hermes's own ideas and proposals for an improvement round wait in Triage. The machine refuses Hermes the commands that release a waiting card. How a new card is created is a rule in the text, tested by cases, and not a refusal.

## The board

| Column | What it means | Who moves the card on |
| :--- | :--- | :--- |
| Triage | An idea of Hermes. Nothing happens until you ask for it | Hermes, with a new card. A proposal you move to Ready yourself |
| Ready | It starts within about a minute, one card at a time | the board |
| In progress | Claude Code works on it, or Hermes reviews it | Hermes |
| Review, assigned to Hermes's profile | Finished, and about to be reviewed by a second model | the board |
| Review, assigned to `user` | **Yours:** a pull request or local work, with the review on the card | you |
| Scheduled | A usage limit was reached. It goes on after the reset, and no message tells you | the board |
| Blocked | **Yours:** a ticket that waits for your go, one question in the middle of the work, or a run that crashed or ran past its 2 hours twice in a row | you, with `/kanban unblock <id> --reason "<your answer>"`, or `"go"` |
| Done | Merged or accepted | |
| Archived | Dropped | |

Claude Code writes the change and Hermes reviews it in a session of its own, so two different models have seen it before you do. The reviewer can send a ticket back once. After that it is yours, with whatever is still open.

## When a ticket is done

It waits in Review under `user`, and you get a message with the link to the pull request and the result. An earlier message that says `In review, do not merge yet` asks nothing of you. Two comments hold the rest: the report, where `Result:` can also say `not done` or `stopped` and `Left:` says what is open, and the review, which starts with `Review:`.

| You want to | You do |
| :--- | :--- |
| Keep the work | merge the pull request, then tell Hermes "ticket ... is merged". It closes the card and removes the worktree |
| Have it changed | type `/kanban reopen-review <id> --reason "<what to change>"`, in words: with a link to the pull request in it the card stands still for a day. The same branch and pull request get one more commit |
| Not use it | close the pull request, then archive the card or tell Hermes "drop ticket ..." and why |

Where your standing approval does not cover the push, the work stays in its worktree and the message says so. Your yes is `/kanban reopen-review <id> --reason "go, push it"`.

Tickets are for your own repositories. Work in anybody else's belongs in a pane.

## What is where

| Path | What it is |
| :--- | :--- |
| `skills/` | What Hermes reads |
| `evals/` | One folder per behaviour that has to hold, such as "a request at the desk starts a card" |
| `tests/check.sh` | Checks the text, this machine's rules and the board, without a model |
| `tests/run-cases.sh` | Runs the behaviour cases on a throwaway board, with the real model or with Claude Code in its place |
| `tests/must-refuse.txt` | Commands the machine has to refuse |

## Install

Give Hermes the folder and its settings. With a plain `config.yaml`:

```yaml
skills:
  external_dirs: [<checkout>/hermes/skills]
  auto_load: [builder-delegation]
  config:
    factory:
      repository: <checkout you work in>
      qa_root: <folder outside every repository>
      off_limits: [<places no ticket may touch>]
kanban:
  auto_decompose: false
  dispatch_profiles: [default]
```

With Nix, pin the repository as an input without a flake and link every folder under `hermes/skills` from it. Link whole folders: Hermes refuses to open a reference that resolves outside the folder of its skill.

```nix
inputs.grimoire = { url = "github:lov3g00d/grimoire"; flake = false; };
```

The pin moves with `nix flake update grimoire` and a rebuild. Without Nix, use two checkouts: a clone at a tag for `external_dirs`, which nobody edits, and the one you work in for `repository`.

Load the Claude Code part from the same pin, so that both halves always change together.

### What the machine has to provide

Permissions are not part of this repository on purpose: a factory that can change its own instructions must not be able to change its own brakes. The machine holds them. `tests/check.sh` tries the first row and looks whether the two settings files exist and deny something. The rest you check yourself.

| The machine provides | Why |
| :--- | :--- |
| Deny rules for everything in `tests/must-refuse.txt`, and for the tool `kanban_unblock` | Hermes pushes nothing, merges nothing and releases no waiting card |
| `~/.config/software-factory/ticket.json` and `improvement-round.json`, settings files for Claude Code | They keep a run away from key files, hidden tests, the running setup and the protected files of this repository. A ticket is also kept from merges, tags and releases, and a round from every remote |
| An `env` block in `ticket.json` that lets git push without a window, see below | Nobody is there to unlock a key |
| `kanban.auto_decompose: false` | With it on, the board rewrites every card in Triage and starts it, on every board, without you. A card you want split you split with the dashboard's button |
| A profile named `user`, a folder `~/.hermes/profiles/user` whose `config.yaml` sets `gateway.standalone: true`, and `kanban.dispatch_profiles` without it | It is you on the board. Hermes hands a finished card only to a profile that exists, and the list keeps the board from starting a session for it |
| A default branch on GitHub that takes only pull requests with passing checks, in every repository where tickets run | It holds for everything that has your login, and a background run has it |
| Approval for edits Hermes proposes to its own skills | See below |
| One card at a time | Two workers would share one plan's usage window |
| `FACTORY_CHAT_ID=<your chat>` in Hermes's `.env`, for the Telegram bot | A card writes to you there. Hermes keeps `TELEGRAM_HOME_CHANNEL` away from the shell a skill uses, so that name does not work |
| `software-factory` as the current board, `hermes kanban boards switch software-factory` | A bare `/kanban unblock <id>` looks only there |
| A login shell for the board's service that finds the installed tools, `systemd-inhibit`, `uuidgen`, `jq` and `herdr` among them | A service with a short PATH finds neither `claude` nor `grep` |

Git takes settings from the environment. With these a background run signs nothing and pushes with the login of `gh`. Only your own repositories get that login. A push to any other fails at once, without a window that asks for a password:

```json
"env": {
  "GIT_ASKPASS": "false",
  "GIT_CONFIG_COUNT": "5",
  "GIT_CONFIG_KEY_0": "commit.gpgSign",
  "GIT_CONFIG_VALUE_0": "false",
  "GIT_CONFIG_KEY_1": "url.https://github.com/<you>/.insteadOf",
  "GIT_CONFIG_VALUE_1": "git@github.com:<you>/",
  "GIT_CONFIG_KEY_2": "credential.https://github.com/<you>.helper",
  "GIT_CONFIG_VALUE_2": "!gh auth git-credential",
  "GIT_CONFIG_KEY_3": "core.sshCommand",
  "GIT_CONFIG_VALUE_3": "false",
  "GIT_CONFIG_KEY_4": "tag.gpgSign",
  "GIT_CONFIG_VALUE_4": "false"
}
```

## How it works on itself

The version that runs is pinned and read-only. It takes a ticket or a proposal about its own source like any other, in a separate worktree.

```text
running version
  -> ticket or improvement round on this repository
  -> change in a worktree, checks, report on the card
  -> you merge
  -> you move the pin and rebuild
  -> that becomes the running version
```

- **You decide at three points:** what is asked for, what is merged, and when the pin moves.
- **Claude Code publishes its own work**, in a pane and in the background alike, as far as your standing approval goes. Hermes publishes nothing: the machine refuses it every push.
- **Protected files.** `skills/factory-ticket/scripts/protected-paths.sh` lists the files that judge changes or hold a boundary. A ticket that touches one ends in Review as `stopped: protected files` and leaves the decision to you. Such a change is a pull request of its own, merged before the text it judges. A round may not touch them at all.
- **Going back** is the previous pin and a rebuild that does not move it again. It holds until the next update, so revert the change here too. When a bad version leaves Hermes unusable, open Claude Code in this repository directly.
- **Queued skill edits.** Hermes sometimes proposes an edit to one of these skills after a run. Reject it and make the same change in a session with Claude Code: only `herdr-agent-relay` can change through a ticket. Approving it creates a personal copy that hides the pinned one from then on.
- **Real work comes first.** The rounds learn from failures in real tasks. Without those there is little to improve.

## Test it

```sh
hermes/tests/check.sh
hermes/tests/run-cases.sh --claude --runs 3 request-at-the-desk-starts-a-card
hermes/tests/run-cases.sh request-at-the-desk-starts-a-card
```

`check.sh` needs no model and takes about half a minute. Run it after a change here, after a change to the machine's rules, and after an update of Hermes. In a ticket it skips the board and says so, so run it from your own shell before you merge.

`run-cases.sh` starts a second Hermes as a profile made for one run, with a board of its own, stand-ins for `claude` and `herdr`, and the skills of this checkout. It takes the model and the approval rules from your configuration and borrows your login, the way Hermes shares one between profiles. Do not give the tests a login of their own: a copied one breaks the original, and a second sign-in with the same OpenAI account [can revoke the first](https://github.com/NousResearch/hermes-agent/issues/47096). Each case is one session on your plan, and a case about the board's worker takes a few minutes. Records go to `evals/results/`, which git ignores.

With `--claude`, Claude Code takes the place of the model. It gets the same skills as its instructions and works on the same kind of board through the command line, so the run counts against your Claude plan and not against the plan of Hermes. It runs in auto mode and without your settings, and the approval rules of Hermes do not apply to it. Use it while a text changes.

The two do not always agree. Claude Code sometimes does the right thing where the text has a gap, and then the case passes before the change too. It is also the stricter reader: it may ask the builder once more where a case allows one prompt. Judge such a case on the real model, and run every new or changed case there once before you rely on the text.

A case is a folder with a `check.sh` that reads what happened, with the helpers of `evals/lib.sh` at hand. With a `prompt.md` it is one chat turn. Without one it is a board run, and its `setup.sh` leaves a card that is ready. A new rule comes with a case that fails before it.

## When something looks wrong

| You see | It means |
| :--- | :--- |
| A card stays in Ready | Another card is running, or the card has no assignee. Hermes picks a card up within about a minute. A link to a pull request in your reason or a comment also holds it, for a day. Then type `/kanban request-review <id> --reviewer user`, and after it `/kanban reopen-review <id> --reason "<what to change>"` without the link |
| A running card has to stop | `/kanban archive <id>` ends Hermes's part only. Then run `pkill -f '[c]laude -p .*<session id>'` with the id from the card's first comment |
| No window opens for a running card | Your default Herdr session is not running. The run goes on without it, and closing the window does not stop it either |
| A run stands still after you closed the lid | The sleep lock holds off the idle timer, not the lid. Leave it open while a card runs |
| The card in Review starts with `Not done:` or `stopped:` | The change did not pass its check, it needed you a second time, the usage limit came back a fourth time, or the change touches a protected file. The job goes on in a session with you, or as a new card that follows it |
| A card you know is in Triage | It was blocked twice, and no command releases it. Ask Hermes for the job again |
| `/kanban unblock` says that it expected an argument | The answer starts with a dash. Begin it with a word |
| Hermes has a profile `factory-test-` with a number | A case is running. When none is, a run was killed and you can delete the profile's folder |
| Hermes reports a change here as live | It is not, until you moved the pin and rebuilt |
