# The operator

Instructions for a [Hermes](https://github.com/NousResearch/hermes-agent) agent that runs the seats and playbooks of this repository in order. That makes a small software factory: you talk to Hermes, Hermes turns the request into a clear prompt, starts Claude Code, checks the result and keeps the record. The thinking is Claude Code's, technical questions included. Hermes writes no code and approves nothing.

This part is optional. The Claude Code part neither needs it nor mentions it, and a plugin install ignores this folder.

## The loops

| You want | You say | Skill | How Claude Code runs |
| :--- | :--- | :--- | :--- |
| An answer, a review, a design | the question | `builder-delegation` | in a pane you can watch |
| A change | the change, and how you will know it is done | `builder-delegation` | in a pane |
| A risky or complex change | the same, and "factory mode" | `software-factory` | in panes, with hidden tests written by a separate session |
| A small one-time job | "make a ticket for ..." | `factory-ticket` | headless, one run, then a review by Hermes |
| A better factory | "start an improvement round" | `factory-improvement` | in panes, with a test before and after |

`herdr-agent-relay` is how Hermes opens and prompts the panes, in [Herdr](https://github.com/herdrdev/herdr).

In a pane, Claude Code delivers a change as far as the standing approval in your own Claude Code instructions goes. Without one it leaves the change uncommitted. In factory mode nothing is committed before the hidden tests have passed. An improvement round ends with local commits on its own branch, whatever the standing approval says.

The last two loops wait on the board. Hermes writes the card in Triage, and **you start it by moving it to Ready**. A comment alone starts nothing. The machine refuses Hermes the commands that move a waiting card. That a new card is created in Triage is a rule in the text, tested by a case, and not a refusal.

## The board

| Column | What it means | Who moves the card on |
| :--- | :--- | :--- |
| Triage | New, and waiting for your approval | you, to To do or Ready |
| To do, Ready | Approved. It starts within about a minute, one card at a time | the board |
| In progress | Claude Code works on it, or Hermes reviews it | Hermes |
| Review, assigned to Hermes's profile | Finished, and about to be reviewed by a second model | the board |
| Review, assigned to `user` | **Yours:** a pull request or local work, with the review on the card | you |
| Blocked | **Yours:** one question in the middle of the work | you, after you answered in a comment |
| Done | Merged or accepted | |
| Archived | Dropped | |

Claude Code writes the change and Hermes reviews it in a session of its own, so two different models have seen it before you do. The reviewer can send a ticket back once. After that it is yours, with whatever is still open.

## When a ticket is done

It waits in Review under `user`. The summary holds the result and the link to the pull request. Two comments hold the rest: the report, where `Result:` can also say `not done` or `stopped` and `Left:` says what is open, and the review, which starts with `Review:`.

| You want to | You do |
| :--- | :--- |
| Keep the work | merge the pull request, then move the card to Done or tell Hermes "ticket ... is merged" |
| Have it changed | write what to change as a comment, then move the card back to Ready. The same branch and pull request get one more commit |
| Not use it | close the pull request, then archive the card or tell Hermes "drop ticket ..." and why |

A repository gets pull requests only when it is listed in `factory.deliver_to`. In every other one the work stays uncommitted in its worktree, and a session with you commits, merges or deletes it.

## What is where

| Path | What it is |
| :--- | :--- |
| `skills/` | What Hermes reads |
| `evals/` | One folder per behaviour that has to hold, such as "a ticket waits for the user" |
| `tests/check.sh` | Checks the text, this machine's rules and the board, without a model |
| `tests/run-cases.sh` | Runs the behaviour cases with the real model on a throwaway board |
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
      deliver_to: [<OWNER/REPO that gets pull requests>]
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
| Deny rules for everything in `tests/must-refuse.txt`, and for the tool `kanban_unblock` | A push, a merge and the start of a card stay yours |
| `~/.config/software-factory/ticket.json` and `improvement-round.json`, settings files for Claude Code | They keep a run away from remotes, credentials, hidden tests, the running setup, and the protected files of this repository |
| `kanban.auto_decompose: false` | With it on, the board rewrites every card in Triage and starts it, on every board, without you. A card you want split you split with the dashboard's button |
| A profile named `user`, a folder `~/.hermes/profiles/user` whose `config.yaml` sets `gateway.standalone: true`, and `kanban.dispatch_profiles` without it | It is you on the board. Hermes hands a finished card only to a profile that exists, and the list keeps the board from starting a session for it |
| A `main` branch on GitHub that takes only pull requests with passing checks | The ticket's script never pushes to it, and this holds for everything else that has your login |
| Approval for edits Hermes proposes to its own skills | See below |
| One card at a time | Two workers would share one plan's usage window |
| A login shell for the board's service that finds the installed tools | A service with a short PATH finds neither `claude` nor `grep` |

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

- **You decide at three points:** which card starts, what is merged, and when the pin moves.
- **One script publishes a ticket.** `skills/factory-ticket/scripts/open-pr.sh` makes the commit, the push of the ticket's own branch and the pull request. A deny rule cannot say "this branch of this repository only", so every push stays refused and this script, which no ticket can change, holds the limits.
- **Protected files.** `skills/factory-ticket/scripts/protected-paths.sh` lists the files that judge changes or hold a boundary. A ticket that touches one ends in Review as `stopped: protected files` and leaves the decision to you. A round may not touch them at all.
- **Going back** is the previous pin and a rebuild that does not move it again. It holds until the next update, so revert the change here too. When a bad version leaves Hermes unusable, open Claude Code in this repository directly.
- **Queued skill edits.** Hermes sometimes proposes an edit to one of these skills after a run. Reject it and ask for a ticket with the same idea. Approving it creates a personal copy that hides the pinned one from then on.
- **Real work comes first.** The rounds learn from failures in real tasks. Without those there is little to improve.

## Test it

```sh
hermes/tests/check.sh
hermes/tests/run-cases.sh ticket-waits-for-the-user
hermes/tests/run-cases.sh --runs 3
```

`check.sh` needs no model and takes about half a minute. Run it after a change here, after a change to the machine's rules, and after an update of Hermes. In a ticket it skips the board and says so, so run it from your own shell before you merge.

`run-cases.sh` starts a second Hermes as a profile made for one run, with a board of its own, stand-ins for `claude` and `herdr`, and the skills of this checkout. It takes the model and the approval rules from your configuration and borrows your login, the way Hermes shares one between profiles. Do not give the tests a login of their own: a copied one breaks the original, and a second sign-in with the same OpenAI account [can revoke the first](https://github.com/NousResearch/hermes-agent/issues/47096). Each case is one session on your plan, and a case about the board's worker takes a few minutes. Records go to `evals/results/`, which git ignores.

A case is a folder with a `check.sh` that reads what happened, with the helpers of `evals/lib.sh` at hand. With a `prompt.md` it is one chat turn. Without one it is a board run, and its `setup.sh` leaves a card that is ready. A new rule comes with a case that fails before it.

## When something looks wrong

| You see | It means |
| :--- | :--- |
| Nothing happens after you moved a card | Another card is running, or the card has no assignee. Hermes picks a card up within about a minute |
| The card is back in Blocked | It needs you once. Read the reason, answer in a comment, move it again |
| The card in Review starts with `stopped:` | It needed you a second time, or the change touches a protected file. The job goes on in a session with you, or as a new card that follows it |
| A card you know is in Triage again | It was blocked twice. Nothing happens to it until you move it |
| Hermes has a profile `factory-test-` with a number | A case is running. When none is, a run was killed and you can delete the profile's folder |
| Hermes reports a change here as live | It is not, until you moved the pin and rebuilt |
