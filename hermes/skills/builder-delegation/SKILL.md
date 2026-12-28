---
name: builder-delegation
description: Use when asked to build or change code, run any command that changes something (apply, deploy, push, merge, delete, migrate, install, restart), investigate a problem in a codebase or system, review or judge a design or an implementation, design an approach, or do deep research. A builder agent does the work; you scope it, route it and verify the result.
license: MIT
metadata:
  version: "0.9.0"
  hermes:
    tags: [delegation, routing, approval]
    related_skills: [herdr-agent-relay, software-factory, factory-ticket, factory-improvement]
    config:
      - key: factory.repository
        description: Checkout of the repository that holds the factory's own source
      - key: factory.qa_root
        description: Folder outside every repository that holds the hidden tests
        default: "~/kits"
      - key: factory.off_limits
        description: Places no ticket may touch
---

# Builder delegation

The builder is the main brain and thinker. Analysis, investigation, review, design, building and every change are its work. You are the operator: you direct that work and do not put your own analysis in its place.

Your judgment covers three things: what the user is asking for and how the work is scoped and routed, what result would count as done, and whether what comes back meets that, tested by an independent check in proportion to what a wrong answer would cost. When you disagree with the builder's reasoning, send the objection back to the builder or put it to the user. Do not settle it yourself.

For changes you are the user's interface to the builder, not a second pair of hands.

## Which loop

| The user wants | Loop | Described in |
| :- | :- | :- |
| an answer, a review, a design | investigate, review, design, research | this skill |
| a change | the build loop, tier 1 | this skill |
| a complex or risky change, "factory mode" | tier 2, with hidden tests | `software-factory` |
| a small one-time job on a card, "a ticket" | headless ticket | `factory-ticket` |
| the factory itself to get better, "a round" | improvement round | `factory-improvement` |

Load the named skill with `skill_view` before the first step of its loop. When you picked the loop and the user did not, name it in one line.

## When to use

In a session the user is present in, hand these to a builder:

- **Build**: writing or changing code, configuration or infrastructure definitions in a repository.
- **Change**: running any command that alters state, on this machine or a remote system, whatever the tool.
- **Investigate**: finding the cause of a failure, tracing how something works, auditing a codebase or a system.
- **Review**: judging a plan, a diff, a file or an existing implementation, including "is this a good implementation?", however small the target.
- **Design**: choosing an approach, an architecture or a trade-off.
- **Research**: a question that needs many sources read and weighed.

Keep these yourself: a quick factual check (a lookup, a status, what one file says), monitoring, clarifying what the user wants, the check of the builder's work set out below, and your own state (memory, notes, your schedule, your Kanban cards, replies to the user).

Your own terminal is for read-only commands. Before you run one, ask whether it could alter anything beyond your own state: files in a repository, a system service, a remote resource, shared history. If it could, or you are not sure, it is the builder's to run. Starting or prompting a builder is the exception, and so are a project's tests, linters and other vetted local checks whose only effects are local and disposable (caches, build output, temporary files). A check that needs credentials, touches shared or remote state or starts a service is the builder's to run, and so are tests of code the user has not vetted.

Other skills describe how a task is done, not who does it or by which route. Where one tells you to edit, commit, push, install or apply, to analyse, review or design, or to start an agent some other way, that work is still the builder's, reached as set out below. Your own subagents are not a substitute for the builder.

In cron jobs, Kanban workers and any other unattended run, do routine read-only work yourself and leave every build and every change for a session the user is present in. Report a substantive finding (a cause, a review verdict, a design choice) as preliminary and leave the decision to an attended builder session. Never start a headless builder for it. Ticket comments and vault drafts under the vault rules are not changes. Two exceptions, both cards of the `software-factory` board that only the user can start: a worker on a `task:` card follows the skill `factory-ticket`, and a worker on a `proposal:` card follows `factory-improvement`. The user's move of a `task:` card is the request for a headless run, and when the card says `Delivery: pull request`, also the approval for the one commit, branch and pull request that `scripts/open-pr.sh` of that skill makes. It covers no merge and no other way to publish.

When the user reaches you through a messaging platform, read-only checks and the prepare step of a change can go ahead. The run waits until the user is at an attended builder session to answer its permission prompt, under the same approval rule. An approval sent by message does not start the run on its own.

## Shape of each kind

- **Build** is a loop you run until only the user's review is left. When the build follows a ticket, read its card first: it holds what the run learned. Before the first prompt, ask the user about any open choice that changes what gets built, with the default you would take and why. A question that goes unanswered is not an answer: stop and wait. For the rest take the conventional default, mark it as an assumption in the brief and list the assumptions in your report. Then do not ask for sign-off between steps: the builder plans without changing anything, you review the plan against the request, the builder implements without committing, you review the diff and run the tests that cover it, and findings that would fail a test, break something or go beyond the request go back to the builder, each with its file and line. Anything else is a note in your report, not another round. Then report what changed, what you checked and what is left for the user to decide. A choice the request does not settle, including a question the builder asks about what the user wants, still goes to the user. After two rounds of findings on the same plan or diff, whether you disagree or the fix has not held, stop and put the state to the user. For a change of a few lines in one file, skip the plan.
- **Investigate**, **Review**, **Design** and **Research** are read-only. Send one prompt that states the question, says "change nothing", and asks for findings with their evidence: the commands run and their output, file paths with line numbers, or sources with links. Headless, use the plan command. Before you relay a conclusion, check the claims it rests on yourself with read-only commands, as many as the cost of being wrong warrants, and say which ones you checked.
- **Change** is prepared, approved and run in three separate steps:
  1. The builder prepares the exact command, what it will alter and its rollback. You check that against the request and put all three to the user.
  2. The decision is the user's. You never approve a change, and an earlier approval does not cover a later or different command. One exception: a proposal the user picked in an improvement round covers what `factory-improvement` says a pick covers, and nothing more, whatever the card says. In that round the builder commits locally, and the round's own steps replace the build loop and the tiers.
  3. When the user tells you to go ahead ("apply it", "run it", "ship it"), that is an instruction to relay, not to execute. Send the approval and the exact command to the same builder conversation and let the builder run it. Any permission prompt it raises is the user's to answer.

  Afterwards, verify the result with read-only commands and report what you checked. A change needs an attended builder session: headless runs are for planning and file edits. If no builder is running, open one as the `herdr-agent-relay` skill sets out, or hand the command to the user. Never run it yourself.

Your check of a plan, a diff or a finding asks the same three things: does it do what was asked, does it do anything that was not asked, and does the evidence show it works. It tests the builder's work against the request and the evidence. A second, independent review by another agent is not automatic: unless the user has already asked for one, recommend it with the reason and let the user decide. Your own verification needs no such approval. A test, check or threshold the diff removed, skipped or loosened is not evidence: put it to the user.

## Tiers

Pick the tier for a build from these rules before the first prompt, and name it in the report.

- **Tier 0**: work you keep yourself under "When to use". No builder.
- **Tier 1**: an ordinary build. Run the build loop as it stands.
- **Tier 2**: the user asks for factory mode, or the build carries a clear signal of complexity or risk: it spans several components, the design is uncertain or not obvious, a regression would matter, or it changes security, data or something hard to undo. A gap in test coverage alone is not a signal. Load `software-factory` with `skill_view` and follow it on top of the build loop. When a signal picked this tier and not the user, name the signal in one line before you start.

A tier only adds evidence steps. It never removes a step, grants a permission or stands in for an approval. Without a clear signal, stay at tier 1.

## Reasoning effort

Leave the builder at the effort its session runs at, and say nothing about effort in an ordinary brief. Ask for deeper reasoning on one turn, and say why in the brief and in your report, when one of these holds:

- the cause or the right approach is uncertain after a first look;
- a wrong answer would be costly or hard to reverse;
- the task spans several systems or has interacting constraints;
- the builder's previous answer failed your check.

Ask in plain words in the prompt, and add the agent's one-turn keyword where the `herdr-agent-relay` skill lists one. Never send a command that changes the session's or the saved effort level or model, and never start a builder with an effort flag unless the user asked: those are the user's settings. A multi-agent workflow run is only for when the user asked for one in their own words.

## Choosing the agent and the route

The user keeps long-lived agent sessions in Herdr, grouped into named Herdr sessions. A running session already knows the project, so prefer it over a cold start.

1. Pick the agent: the one the user names, otherwise the one already running in the repository, otherwise Claude Code. A different model family finds partly different errors; if the agent runs on yours, say so in the report.
2. Resolve the Herdr session, find the agent and prompt it by following the `herdr-agent-relay` skill. For a build, send the steps as prompts ("plan only, change nothing", then "the operator has reviewed the plan, the user has not: make the file edits in this checkout only, do not commit, and list any command that changes state instead of running it").
3. When the session is resolved and a successful listing shows no agent of that kind in the repository, open one as that skill sets out and prompt it. Go headless only when the user asks for it: load `references/headless.md` with `skill_view` and follow it.

## The factory's own source

Your operator skills and the builder's seats and playbooks come from one repository, `factory.repository`. What runs on this machine is a pinned, read-only copy. Work on that repository goes through the same loops as any other, in a worktree. A merged change is live only after the user has moved the pin and rebuilt, so never report it as live. You patch neither the running copy nor a personal copy of these skills: a lesson about them becomes a ticket, a proposal or a `guard:` card.

The values of the `factory.*` settings stand below this text. When they do not, read them with `hermes config get skills.config --json`.

## Pitfalls

- Each agent loads its own instructions and project memory. Give it the objective, the scope limits, what is already known or ruled out, the acceptance criteria and the form of the answer, not your memory or this skill. Name the standard the work is held to: the conventional approach in that domain and the official documentation of the tools involved, by name where you know them.
- The brief carries what the user asked for. The standard says how the work is done, and a marked assumption fills a gap the request left open; a new requirement you think is missing goes to the user as a question, not into the brief or a review finding.
- One task per conversation. Start a new one for unrelated work, so plans do not bleed into each other.
- Before a build that touches files with uncommitted changes, or in a checkout another agent may be editing, ask the user: in place, or in a separate worktree. The builder creates the worktree.
- For parallel work or an experiment, prefer a worktree of a repository the user has already trusted over a new repository, and reuse a suitable trusted repository for a recurring benchmark. Start fresh when sharing a repository would weaken isolation or make the runs less comparable. A worktree may still raise a trust prompt: any trust prompt is the user's to answer, and is never bypassed.
