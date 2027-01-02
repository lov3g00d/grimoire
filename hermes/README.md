# The operator

Instructions for a [Hermes](https://github.com/NousResearch/hermes-agent) agent that runs the seats and playbooks of this repository in order. That makes a small software factory: you talk to Hermes, Hermes turns the request into a clear prompt, starts Claude Code, checks the result and keeps the record. The thinking is Claude Code's, technical questions included. Hermes writes no code and approves nothing.

This part is optional. The Claude Code part neither needs it nor mentions it, and a plugin install ignores this folder. The idea behind both, the reasons and the roadmap are in the [main README](../README.md).

| Who | Does | Never |
| :--- | :--- | :--- |
| You | ask, answer the one question that changes the work, approve the plan of a big job, merge | |
| Hermes | clears up the request, asks the four questions of the loop, starts Claude Code, reviews the result, keeps the board | writes code, answers technical questions, pushes, merges, releases a waiting card |
| Claude Code | plans, builds, tests, writes the documents, delivers as far as your standing approval goes | merges |
| The board | starts a card when it is its turn, holds back a part until the card before it is closed | decides what is worth doing |
| The machine | refuses what nobody may do, whatever a text says | |

## The loop

Every change runs through one loop: four questions, then prepare, build, check, deliver, learn. You ask at the start and merge at the end. Hermes answers the questions from the job itself, or you do it with a few words.

| Question | Usually | Otherwise | You can say | Skill |
| :--- | :--- | :--- | :--- | :--- |
| Is it clear? | yes | one question to you, when your answer changes what gets built | | `builder-delegation` |
| Too big for one change? | no | Claude Code cuts it into parts and you approve the plan once | "make a plan first", or "no plan" | `builder-delegation` |
| Would a revert undo a mistake? | yes | hidden tests are written first, as for lost data or a message that is out | "factory mode" | `software-factory` |
| Where? | in a pane of Herdr, where you can watch and talk | on a card in the background | "in the background", "make a ticket for ..." | `factory-ticket` |

Each question gets its own answer. A big job can have one part with hidden tests and four without.

A security check comes on top when a change touches a login, a secret, a permission, money or input from outside.

A question, a review or a design is no loop. It goes to Claude Code as one prompt, and you get its answer. Ideas for a better factory come when you ask for "an improvement round": you pick one, and it runs like any other job, on the card it already has. That skill is `factory-improvement`.

**The pane and the card differ only in where the work runs:** the same Claude Code, prompt and rules. In a pane a finding can go back twice. On a card it goes back once and then the card is yours. In both, Claude Code delivers a change as far as the standing approval in your own Claude Code instructions goes. Without one it leaves the change uncommitted. With hidden tests nothing is committed before they have passed.

| | In a pane | On a card |
| :--- | :--- | :--- |
| Good for | most jobs, and always work in a repository that is not yours | a job you want out of the way, in a repository of your own, when a command can show that it is done |
| You are asked | in the chat | with a message, and the card waits in Blocked |
| The chat with Hermes | stays with the job until it is delivered | is free at once |
| The parts of a plan | in the tracker of the project or in the plan file, and one after the other. One that builds on another starts when you say that the first is merged | a card each. One that builds on another waits until you have said that the first is merged |

**A card you ask for in a chat at your machine starts by itself.** One you ask for through a messaging platform waits in Blocked, because Hermes cannot tell a forwarded text from your own words there, and so does one where your words leave open whether it should start now. You release it with `/kanban unblock <id> --reason "go"`. Hermes's own ideas wait in Triage. The machine refuses Hermes the commands that release a waiting card. How a new card is created is a rule in the text, tested by cases, and not a refusal.

## One job, from your sentence to the merge

You write "README.md does not say how to run the script, add that" in the Hermes chat.

1. **Four questions.** Hermes looks whether a card or a branch did it already. It is clear, it is one change, a revert undoes it, and you did not ask for the background. So it runs in a pane.
2. **Prepare and build.** Hermes opens a tab with Claude Code in the repository, or uses the one that already works on this, and sends it your sentence with the goal and the check around it. Claude Code works in a worktree of its own. You can watch and type there at any time.
3. **Deliver.** Claude Code commits, pushes its branch, opens the pull request and waits for its checks.
4. **Check.** Hermes reads the diff on another model than the one that wrote it, and runs the tests that cover it. A defect goes back.
5. **You** get the link and the result in the chat, with what nobody could check. Hermes closes the tab it opened and names the id that brings the conversation back.
6. **Merge.** You merge and tell Hermes, or you say "merge it" and Claude Code does it. Claude Code then checks that the change works on `main` and removes its branch and worktree.
7. **Learn.** When something went wrong on the way, one idea lies in Triage.

With "in the background" at the end of your sentence step 2 is a card in place of a tab. It holds your sentence word for word, the goal, the check and what stays untouched, and it starts within a minute. Claude Code runs without a window you have to keep open, the review comes from a fresh session of Hermes, and you get one message with the link. Tell Hermes when you have merged: it closes the card and removes the worktree.

**A task from a tracker** starts the same way: "do SHOP-12". Claude Code reads it there, comments included, because Hermes has no access to it.

**A big job** starts with a plan: the goal, one line for each part with its check, the check of the whole, and where the parts are filed. After your one yes every part goes through the steps above. A part that turns out to be still too big is split once more, and Hermes tells you so without asking again, unless the job grows beyond what you approved. In a pane each piece gets its own pull request, on a card its own commit. When the last part is merged, Hermes runs all checks together and holds the result against your first sentence.

Nothing watches GitHub for a merge, so a part that builds on another stands still until you say that the first is merged.

## The skills

| Skill | Holds | Loaded |
| :--- | :--- | :--- |
| [`builder-delegation`](skills/builder-delegation/SKILL.md) | the loop and its four questions, big jobs, how a request becomes a prompt, what Hermes keeps itself | in every session |
| [`factory-ticket`](skills/factory-ticket/SKILL.md) | the card, the run in the background, the review, what happens after your decision | by the board and when a card is written |
| [`herdr-agent-relay`](skills/herdr-agent-relay/SKILL.md) | how Hermes opens, prompts, waits for and closes a pane, in [Herdr](https://github.com/herdrdev/herdr) | for work in a pane |
| [`software-factory`](skills/software-factory/SKILL.md) | hidden tests: the separate test session, the frozen kit, the run on the finished change | in factory mode |
| [`factory-improvement`](skills/factory-improvement/SKILL.md) | what trouble leaves behind, and how a change of the factory proves itself | after a job, and for a change of this repository |

## The board

Only jobs in the background and ideas are on it. Every other task lives where its project keeps them, in a tracker such as Linear or in the plan file, and Claude Code writes there with the playbook [`tracker`](../skills/tracker/SKILL.md). The board does the same five things with a task and one more: it starts the work.

| | Plan file | Linear | The board |
| :--- | :--- | :--- | :--- |
| Read a task | read the file | open the issue | open the card |
| File the parts | lines in the plan | sub-issues | cards |
| One waits for another | "Builds on 1" | "blocked by" | parent card |
| State | a tick, and a line below | the states of the team | the columns |
| Report the result | a line below the part | a comment | a comment |
| Starts the work | no | no | yes |

```mermaid
flowchart LR
  triage([Triage]) -- you ask for it --> ready[Ready]
  todo[Todo] -- the part before it is closed --> ready
  ready --> progress[In progress]
  progress --> second[Review by Hermes]
  second -- a defect, once --> ready
  second --> yours([Review for you])
  yours -- you merged --> done[Done]
  yours -- you want a change --> ready
  progress -- one question --> blocked([Blocked])
  blocked -- your answer --> ready
  progress -- usage limit --> scheduled[Scheduled]
  scheduled -- after the reset --> ready
  classDef you fill:#fbe6d8,stroke:#b4480f,color:#17262b
  class triage,yours,blocked you
```

Orange is what waits for you.

| Column | What it means | Who moves the card on |
| :--- | :--- | :--- |
| Triage | An idea of Hermes, or a card that was blocked twice. Nothing happens until you ask for it | Hermes, with a new card. A proposal you move to Ready yourself |
| Todo | A part of a plan that waits for the part before it | the board, once that card is closed |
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
| Not use it | close the pull request, then tell Hermes "drop ticket ..." and why. Do not archive a part of a plan yourself: the board treats an archived card like a finished one and starts the parts that wait for it |

Where your standing approval does not cover the push, the work stays in its worktree and the message says so. Your yes is `/kanban reopen-review <id> --reason "go, push it"`.

Tickets are for your own repositories. Work in anybody else's always runs in a pane.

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

Permissions are not part of this repository on purpose: a factory that can change its own instructions must not be able to change its own brakes. The machine holds them. `tests/check.sh` tries the first row, looks whether the settings file exists and denies something, and reads the board and `factory.*` settings. The rest you check yourself.

| The machine provides | Why |
| :--- | :--- |
| Deny rules for everything in `tests/must-refuse.txt`, and for the tool `kanban_unblock` | Hermes pushes nothing, merges nothing and releases no waiting card |
| `~/.config/software-factory/ticket.json`, a settings file for Claude Code | It keeps a run away from key files, hidden tests, the running setup and the protected files of this repository. It also refuses merges, tags and releases |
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
  -> ticket or picked proposal on this repository
  -> change in a worktree, checks, report on the card
  -> you merge
  -> you move the pin and rebuild
  -> that becomes the running version
```

- **You decide at three points:** what is asked for, what is merged, and when the pin moves.
- **Claude Code publishes its own work**, in a pane and in the background alike, as far as your standing approval goes. Hermes publishes nothing: the machine refuses it every push.
- **Protected files.** `skills/factory-ticket/scripts/protected-paths.sh` lists the files that judge changes or hold a boundary. A ticket that touches one ends in Review as `stopped: protected files` and leaves the decision to you. Such a change is a pull request of its own, merged before the text it judges.
- **Going back** is the previous pin and a rebuild that does not move it again. It holds until the next update, so revert the change here too. When a bad version leaves Hermes unusable, open Claude Code in this repository directly.
- **What a ticket cannot change.** Of the skills here only `herdr-agent-relay` can change through a ticket. The others are protected files and change in a session with Claude Code, on your word.
- **Queued skill edits.** Hermes sometimes proposes an edit to one of these skills after a run. Reject it and make the same change in a session with Claude Code. Approving it creates a personal copy that hides the pinned one from then on.
- **Real work comes first.** Ideas come from trouble in real jobs. Without those there is little to improve.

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

A case is a folder with a `check.sh` that reads what happened, with the helpers of `evals/lib.sh` at hand. With a `prompt.md` it is one chat turn. Without one it is a board run, and its `setup.sh` leaves a card that is ready or in review. A new rule comes with a case that fails before it.

## When something looks wrong

| You see | It means |
| :--- | :--- |
| A card stays in Ready | Another card is running, or the card has no assignee. Hermes picks a card up within about a minute. A link to a pull request in your reason or a comment also holds it, for a day. Then type `/kanban request-review <id> --reviewer user`, and after it `/kanban reopen-review <id> --reason "<what to change>"` without the link |
| A running card has to stop | For a part of a plan, first archive the cards that wait for it, the last one first, or they start. `/kanban archive <id>` ends Hermes's part only. Then run `pkill -f '[c]laude -p .*<session id>'` with the id from the card's first comment |
| No window opens for a running card | Your default Herdr session is not running. The run goes on without it, and closing the window does not stop it either |
| A run stands still after you closed the lid | The sleep lock holds off the idle timer, not the lid. Leave it open while a card runs |
| The card in Review starts with `Not done:` or `stopped:` | The change did not pass its check, it needed you a second time, the usage limit came back a fourth time, or the change touches a protected file. The job goes on in a session with you, or as a new card that follows it |
| A card you know is in Triage | It was blocked twice, and no command releases it. Ask Hermes for the job again |
| `/kanban unblock` says that it expected an argument | The answer starts with a dash. Begin it with a word |
| Hermes has a profile `factory-test-` with a number | A case is running. When none is, a run was killed and you can delete the profile's folder |
| Hermes reports a change here as live | It is not, until you moved the pin and rebuilt |
