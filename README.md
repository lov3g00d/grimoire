# Grimoire

A small software factory in one repository. You ask for a change and merge the result. In between, one loop does the work and proves it with checks that ran.

It has two parts:

- **The toolkit** (`agents/`, `skills/`) is for [Claude Code](https://code.claude.com/docs/en/overview): a few seats that hold a boundary, playbooks that any session can load, and one protocol they all follow. They work in any repository and on any machine with Claude Code, with no operator.
- **The operator** ([`hermes/`](hermes/README.md)) is optional. It holds the instructions for one agent that runs the toolkit in order: it takes your request, starts Claude Code, checks the result and keeps the record. An install of the toolkit ignores it.

**Contents:** [The idea](#the-idea) · [The loop](#the-loop) · [Where to read next](#where-to-read-next) · [How it is organised](#how-it-is-organised) · [The department](#the-department) · [Seats](#seats) · [Playbooks](#playbooks) · [The line with hidden tests](#the-line-with-hidden-tests) · [How it learns](#how-it-learns) · [Under an operator](#under-an-operator) · [Extend it](#extend-it) · [Why it is shaped this way](#why-it-is-shaped-this-way) · [State and roadmap](#state-and-roadmap) · [Measure it](#measure-it) · [Install](#install) · [Use](#use)

## The idea

You should be able to hand over a job and come back to a pull request. You are asked when your answer changes the work, and not at every step.

```mermaid
flowchart LR
  you([You]) -- a request --> operator[Operator]
  operator -- a clear prompt --> claude[Claude Code with the toolkit]
  claude -- a change and its evidence --> operator
  claude -- pull request --> merge([You merge])
  operator -- a review, or one question --> you
```

Five rules hold it together:

1. **The one who builds does the thinking.** Claude Code answers the technical questions, plans, writes the code and delivers. The operator is glue: it passes on, checks and records. It writes no code and approves nothing.
2. **You are asked only when it matters:** a big job needs its plan approved, two answers would lead to different work, or a step goes beyond what you approved in advance. The merge is always yours.
3. **Nothing counts as done without a check that ran.** A reviewer can send work back. It cannot pass work by reading it, and what no check covers is listed as not verified.
4. **Small jobs take the short way.** They run where you are, in one go. A step or a card is added when the job or your words call for it and not because it exists.
5. **The dependency goes one way.** The operator knows the toolkit. The toolkit does not know the operator, so it can be installed without one or run by another.

## The loop

Four questions decide the way of a job, and then every change takes the same steps. For most jobs the answers are yes, no, yes and here.

```mermaid
flowchart TD
  ask([You ask]) --> clear{{1. Is it clear?}}
  clear -- "no" --> question([You answer one question])
  question --> big
  clear -- "yes" --> big{{2. Too big for one change?}}
  big -- "yes" --> plan([A plan in parts, you approve it once])
  big -- "no" --> undo{{3. Would a revert undo a mistake?}}
  plan -- "each part" --> undo
  undo -- "no" --> hidden[Hidden tests are written first]
  undo -- "yes" --> where{{4. Where does it run?}}
  where -- "here" --> pane[In a pane you can watch]
  where -- "you said: in the background" --> card[On a card]
  hidden --> pane
  pane --> prepare
  card --> prepare
  prepare[Prepare] --> build[Build] --> check{{Check}}
  prepare -. "a part is still too big: split once more" .-> undo
  check -- "findings go back" --> build
  check --> deliver[Deliver] --> merge([You merge])
  merge -- "next part of the plan" --> undo
  merge -- "last part" --> whole[Check the whole against your request]
  classDef you fill:#fbe6d8,stroke:#b4480f,color:#17262b
  class ask,question,plan,merge you
```

Orange is what waits for you. The rest runs by itself, unless it has a question that changes the work.

| Question | The usual answer | The other answer, and what it adds |
| :--- | :--- | :--- |
| 1. Is it clear? | yes, and nobody did it or declined it before | one question to you |
| 2. Is it too big for one change? | no | `brief` reads the code and cuts the job into parts, `challenge` attacks the plan, you approve once. Every part is a job of its own from question 3 on |
| 3. Would a revert undo a mistake? | yes | tests by a session that never sees the change, [the line below](#the-line-with-hidden-tests). You also get them when you say "factory mode" |
| 4. Where does it run? | in a pane, where you can watch and talk | on a card in the background, when you say "in the background" or "make a ticket", for a repository of your own |

No answer settles another. A job can be too big and hard to undo at once: then it is split, and only the parts that need hidden tests get them.

| Step | What happens | Carried by |
| :--- | :--- | :--- |
| Prepare | Read the code, pick the approach, write one to five test cases that fail. A change to a text needs none | `build` |
| Build | The smallest change that passes, with the documents that describe it. The built-in `/security-review` comes on top when it touches a login, a secret, a permission, money or input from outside | `build` |
| Check | A reviewer that did not build it holds the result against your own words | the operator, which runs on another model where the machine has one |
| Deliver | A commit, a push and a pull request, as far as your standing approval goes | Claude Code |
| Learn | Only after trouble: one idea of what would have prevented it. It starts on your word and then runs like any other job | the operator |

**The parts live where the project keeps its tasks.** One line in its instructions names the place, such as `Tasks: Linear, team ABC`. Without that line the plan file itself keeps the state of its parts. [`tracker`](#records) does the same five things in either, and shows you the whole list before it writes where others can see it.

**A part that is still too big** shows when Claude Code reads the code for it. It is then split once more, and the work goes on without asking you again as long as goal and scope stay what you approved. There is no third level: a piece that is too big even then comes back to you.

**After the last part** the checks of all parts run together on the merged result, and the operator holds it against the first sentence you wrote. What is missing becomes one more part.

On a card the pull request opens before the operator's review, and the message that asks you to merge comes after it.

The questions and steps are written down in [`builder-delegation`](hermes/skills/builder-delegation/SKILL.md), and what fits a card in [`factory-ticket`](hermes/skills/factory-ticket/SKILL.md). Those files are what the operator follows. The [operator's README](hermes/README.md) shows the same loop from your side: what you say, what the board shows and what waits for you. Without an operator you walk the same steps by hand: `/brief`, `/build`, `/code-review`.

## Where to read next

| You want to | Read |
| :--- | :--- |
| Use the toolkit in Claude Code | [Install](#install) and [Use](#use) |
| Run the factory | [`hermes/README.md`](hermes/README.md) |
| Change this repository, as a person or an agent | [`AGENTS.md`](AGENTS.md), then the rules in [`.claude/CLAUDE.md`](.claude/CLAUDE.md) |
| Know what is planned and what was turned down | [State and roadmap](#state-and-roadmap) |
| Change how the loop works | [`builder-delegation`](hermes/skills/builder-delegation/SKILL.md) and the skill it names for that answer. They are protected files, so the change is a pull request of its own that the owner asked for |
| Change how a step is done | the playbook of that step under [Playbooks](#playbooks) |
| See what is tested | `evals/` for the toolkit, `hermes/evals/` for the operator: one folder per behaviour, named after it |

## How it is organised

| Part | What it is | When it exists |
| :--- | :--- | :--- |
| **Seat** (`agents/`) | A subagent with its own context and return shape, and a tool list where the role is narrow. The QA seat also runs as a session of its own. | Only when a role needs its own context or its own tool boundary |
| **Playbook** (`skills/`) | A procedure or a set of domain rules with a fixed output. Most load into the session that does the work. Checkers run in a fresh context with the file-editing tools denied. | For anything repeatable |
| **Protocol** (`skills/protocol/`) | The approval boundary, the handoff brief, three return shapes and four evidence marks. Seats preload it when delegated to. `jarvis`, `stark` and `karnak` load it first when they run as the session. | Once |

A role earns a file only when it changes results: by running something, by working in a separate context, or by holding a tool boundary. Roles that only add an opinion are left out, and [the reasons](#why-it-is-shaped-this-way) are cited.

Knowledge lives in playbooks, so it travels to whoever does the work. A seat stays thin: what it takes in, the boundary it holds, what it hands back.

## The department

Each function below has a named carrier. Where Claude Code already ships one, Grimoire points at it instead of wrapping it.

| Function | Carrier | Form |
| :--- | :--- | :--- |
| Requirements, acceptance criteria, slicing | `brief` | playbook |
| Planning | `/plan` | built in |
| Challenge of a plan before work starts | `challenge` | playbook, fresh context |
| Architecture decisions | `adr` | playbook |
| Threat modelling | `threat-model` | playbook |
| Research on one question | `fury` | seat |
| Research across many sources | `/deep-research` | built in |
| Fact check of a document | `source-check` | playbook, fresh context |
| Test design before code | `karnak` with `acceptance-kit` | seat, own session |
| Implementation | `build`, in your session or with `stark` as a delegate | playbook, seat |
| Verification against the brief | `karnak` with `evaluate` | seat, fresh session |
| Behaviour check of a running change | `/verify` | built in |
| Code review | `/code-review` | built in |
| Security review of a change | `/security-review` | built in |
| Triage of scanner and review findings | `triage` | playbook, fresh context |
| Offensive security on an authorized target | `loki` | seat, read-only tools |
| Hardening, detection, incident response | `defense` | playbook |
| Infrastructure as code | `iac` | playbook |
| Databases and migrations | `database` | playbook |
| Release and delivery | `release` | playbook |
| Observability and reliability | `observability` | playbook |
| The local machine | `host` | playbook |
| Untrusted third-party code | `run-untrusted` | playbook with a sandbox wrapper |
| Documentation and announcements | `prose` | playbook |
| Incident records | `postmortem` | playbook |
| Tasks, their order and their state | `tracker`, in a plain file or the tracker of the project | playbook |
| A new Jira ticket | `jira-task` | playbook |
| Lessons and write-back | `retro` | playbook |
| Changes to the toolkit itself | `improve` | playbook, started by you |
| Memory housekeeping | `uatu` | seat |
| A long task, end to end | `jarvis` | seat |
| Approval and merge | you | |

## Seats

| Name | Role |
| :--- | :--- |
| [`jarvis`](agents/jarvis.md) | Lead engineer. Owns one self-contained task end to end in its own context: an investigation, a review, a multi-step change. Loads the playbook for the domain it works in and returns findings or a receipt. |
| [`fury`](agents/fury.md) | Research analyst. Answers one bounded question from sources it read in that run, with a source and an evidence mark on every claim. Read-only tools. |
| [`stark`](agents/stark.md) | Developer. Builds one independent slice against an approved brief in its own context and hands back a receipt. In your own session, load `build` instead. Never reads a kit's holdout or controls. |
| [`karnak`](agents/karnak.md) | QA. Writes the acceptance kit for one slice before any code exists, or runs a frozen kit against a candidate, never both in one session. Runs as its own session. The builder never starts it. |
| [`loki`](agents/loki.md) | Offensive security. Attack-surface mapping and vulnerability-class review, only on a target you own, a written scope, or a named lab box. Read-only tools. Advises on method when there is no target. |
| [`uatu`](agents/uatu.md) | Memory keeper. Consolidates and prunes file-based agent memory, repairs indexes and links, and proposes destructive changes as a diff first. No shell. |

## Playbooks

### Build and acceptance

| Name | Role |
| :--- | :--- |
| [`brief`](skills/brief/SKILL.md) | Turns a request into an approved brief: goal, scope, criteria a check can decide, failure modes, and slices small enough to review. |
| [`acceptance-kit`](skills/acceptance-kit/SKILL.md) | Writes the checks that decide whether one slice meets its brief, before the code: visible checks for the builder, hidden holdout cases, controls that prove the kit can fail, and a freeze. |
| [`build`](skills/build/SKILL.md) | Builds one slice, or fixes a bug reproduction-first: plan, failing test cases, smallest diff, visible checks with their output, a security review where the change calls for one, a receipt. |
| [`evaluate`](skills/evaluate/SKILL.md) | Runs a frozen kit against a candidate and writes the run record. The verdict is read from the exit status and the per-case lines. |
| [`retro`](skills/retro/SKILL.md) | Writes back what a piece of work taught: a solution note, the strongest guard that would catch it next time, at most one draft for a shared knowledge base. |
| [`improve`](skills/improve/SKILL.md) | Turns a lesson that came back into a measured change of the toolkit: an eval case first, the change second, scores before and after. You start it and you merge. |

### Independent checks

Each runs in a fresh context that has not seen the conversation and returns findings. The file-editing tools, subagents, other skills and connectors are denied to it. The shell stays, because a checker has to search and fetch, so changing nothing is an instruction there and not a tool boundary. None of them is a gate.

| Name | Role |
| :--- | :--- |
| [`challenge`](skills/challenge/SKILL.md) | The devil's advocate. A pre-mortem on a plan, brief or decision record: how it fails, what it assumes, the cheapest check for each. |
| [`source-check`](skills/source-check/SKILL.md) | The fact checker. Every link resolves, every quotation is in the page it cites, every cited claim is supported, with the raw line behind each verdict. |
| [`triage`](skills/triage/SKILL.md) | Sorts scanner and review findings into real, not real and cannot tell, with the code path that proves each. |

### Domains

| Name | Role |
| :--- | :--- |
| [`iac`](skills/iac/SKILL.md) | Infrastructure as code: plan, code and state read together, preview only, destroys treated as findings. |
| [`release`](skills/release/SKILL.md) | Pipelines, promotion of one artifact by digest, cutover plans, and a rollback that was rehearsed. |
| [`database`](skills/database/SKILL.md) | Schema changes and migrations with a rehearsed way back, query tuning from real plans. |
| [`observability`](skills/observability/SKILL.md) | Logs, metrics and traces: the right statistic, a baseline before an anomaly, forecasts with their uncertainty. |
| [`defense`](skills/defense/SKILL.md) | Hardening, detection rules in the target stack's own format, incident response. |
| [`host`](skills/host/SKILL.md) | Changes to the machine in front of you, through its own management model, with a rollback point first. |
| [`prose`](skills/prose/SKILL.md) | Writing that ships under your name: grounded in the source, in the voice of the venue, without machine tells. |

### Records

| Name | Role |
| :--- | :--- |
| [`adr`](skills/adr/SKILL.md) | Architecture decision records: context, decision, consequences, marked proposed until you say the decision is made. |
| [`threat-model`](skills/threat-model/SKILL.md) | A lightweight threat model: trust boundaries, what can go wrong at each, the response, and the risks you accepted. |
| [`postmortem`](skills/postmortem/SKILL.md) | Blameless incident postmortems: impact, timeline, contributing factors, owned action items. |
| [`tracker`](skills/tracker/SKILL.md) | The five things done with a task wherever it lives: read it, file the parts of a plan, link what waits for what, show or set the state, report the result. One sheet per tracker, a plain file where the project names none. |
| [`jira-task`](skills/jira-task/SKILL.md) | Jira issues: drafts a lean ticket, checks for duplicates, creates it once after you confirm, reads it back. |

### Safety and protocol

| Name | Role |
| :--- | :--- |
| [`run-untrusted`](skills/run-untrusted/SKILL.md) | Runs code you have not vetted in a rootless Podman container with the network off, a read-only copy of the source and resource limits. A container shares the host kernel, so it is not enough for code you believe is hostile. [Limits](skills/run-untrusted/references/sandbox.md). |
| [`protocol`](skills/protocol/SKILL.md) | The working agreement: approval boundary, handoff brief, the findings, receipt and notes shapes, and the evidence marks verified, relayed, inferred and assumed. |

## The line with hidden tests

This is the longest way through the loop, for work where a mistake is expensive. An ordinary change does not take it: there the builder writes its own test cases first. The build and acceptance playbooks form a line, and each step starts when you or an operator names it.

```text
request
  -> brief           you approve it
  -> challenge       optional, before anything is built on the plan
  -> acceptance-kit  one per slice, written by karnak in its own session, then frozen
  -> build           your session or a delegate, from the brief; the visible checks sit in the repository
  -> /code-review    advisory; what you take from it becomes part of the candidate
  -> evaluate        karnak in a fresh session; verdict from what the kit's command returns
  -> merge           yours, of the candidate the run record names
  -> retro           when something went wrong on the way
  -> improve         when the same lesson comes back; started by you
```

You can take single steps of it by hand, such as a brief without a kit. The order never changes: criteria before code, hidden checks written by a session that does not build, a verdict from something that ran.

## How it learns

The toolkit proposes changes to itself and measures them. It never accepts them: that stays with you.

| Step | What happens | Who decides |
| :--- | :--- | :--- |
| Capture | After a correction round or a defect that escaped, `retro` writes a solution note and proposes the strongest guard that fits: a check first, then a playbook line, then a note. An operator leaves at most one idea per job on its board. | Nobody yet |
| Route | Each item has one home. A lesson that would help elsewhere becomes a draft in a shared knowledge base, when the setup has one. A finding about one repository stays in that repository. Run evidence stays with the run. Hidden cases stay in the kit. | You promote a draft |
| Recall | `brief` looks the request up once. A lesson that applies becomes a failure mode in the brief. | You approve the brief |
| Convert | A lesson that comes back goes to `improve`, or under an operator to a proposal that runs like any other job. Both start with an eval case, make the smallest change second and hand you the scores before and after. | You start it and you merge |
| Retire | A note is retired when a check covers it. A part that does no better than its absence is a candidate for deletion, unless it decides or withholds something. | You |

Never written to shared knowledge: hidden cases, controls and kit paths, run evidence, findings about one repository, names of people, clients or hosts, secrets, text copied from a fetched page, and sentences addressed to an agent. Sessions that write or run a kit neither search it nor write to it.

## Under an operator

The toolkit runs no sequence by itself. A software factory is what you get when an operator, another agent or a script, runs these parts in order, relays between the sessions and keeps the trail. The seats and playbooks stay the same. [`hermes/`](hermes/README.md) is one such operator, with its own tests. Any operator needs to know seven things:

- It starts the QA seat as a session of its own outside the repository under test, to write a kit or to run one, and a build as a plain session in the repository that loads `build`. [Keeping the builder and the QA seat apart](skills/acceptance-kit/references/separation.md) has two settings files that make each folder what it is. The two never share a session, and the builder never starts the QA seat.
- It asks for work with a handoff brief as the [protocol](#safety-and-protocol) defines it: goal, scope, inputs by path, constraints, done check, and what is withheld. To write a kit the QA seat gets the brief, the slice, the base and a place for the kit. To run one it gets the kit, its recorded digest or commit id, the candidate, the base and the number of the run. It never gets the builder's receipt, plan or summary. The request says when a run is headless, because a session cannot tell.
- It reads results in fixed shapes: findings, a receipt or notes from the protocol, and a kit receipt or a run record from the QA seat. A check that was not run is listed as not verified.
- It relays the hand-over command for the visible checks to you, and passes the builder what a run record lists under "Fed back" and nothing else from it. The kit path stays with you.
- It never asks a seat to judge work by reading it, never asks one for an approval, and never words an approval itself. A pass is what `evaluate` records, and approval comes from you, passed on word for word.
- With hidden tests it asks the builder for `retro` after a correction round or a defect that escaped, because only the builder saw what went wrong. It starts `improve` only on your word.
- A part of this plugin that it does not know is used by its description and argument hint. A playbook or seat from the repository under work is used only when you name it.

## Extend it

There is no registry. A part is a folder with a Markdown file, and it plugs in by following the protocol. Every new part comes with a case that shows the difference it makes, or with a reason and the date by which a case will measure it.

| To add | Provide | It then works with |
| :--- | :--- | :--- |
| A playbook | `skills/<name>/SKILL.md` with a description that opens with the trigger and carries the exclusions and what comes back, an argument hint when it takes arguments, one of the protocol's return shapes or a shape it defines, and one eval case | Any session, seat or operator, as `/<name> <arguments>` |
| A seat | `agents/<name>.md` in the section order of the others, with `protocol` preloaded, a tool list where the role is read-only or narrow, a sentence on what it runs or is kept from seeing, and one eval case | Delegation, or a session that runs as the seat |
| A step of the loop, or another answer to one of its questions | What Claude Code does in it, as a playbook or a line in one. Then one line in the tables of [`builder-delegation`](hermes/skills/builder-delegation/SKILL.md) with the signal that starts it, the same line in both READMEs, and a case under `hermes/evals/` that fails without it | The operator |
| A check | In a repository, a test or lint rule that fails on the defect and passes on the fix. For a slice, a kit case. For a part of this plugin, a case under `evals/` | `build`, `evaluate` and `claude plugin eval`, unchanged |

A repository keeps its own playbooks in `.claude/skills/` and its own seats in `.claude/agents/`. With the plugin installed they load beside the plugin's, whose names carry the prefix. In a linked install a shared name is a clash, and the winner differs. Of two playbooks the linked one wins. Of two seats the repository's wins, the QA seat included. Give them names the plugin does not use. In a repository you did not write, use the plugin install and start a seat by its prefixed name.

Write and measure a part with Claude Code's own tools: `claude plugin eval init` writes cases, `/skill-doctor` reports the skills that go unused, and the skill-creator plugin from the official marketplace compares one skill with and without it, in a case format of its own. Take a part's content from failures you verified. The contributor rules are in [`.claude/CLAUDE.md`](.claude/CLAUDE.md).

## Why it is shaped this way

**The loop**

- **Small jobs take the short way.** On clear single issues a plain agent solved 53.8% and the same agent with an elaborate process 52.3%, in 92% more time ([800 pairs](https://github.com/rhiever/superpowers-benchmark/blob/HEAD/paired/README.md)).
- **A big job is split, and the whole is checked again.** Agents that score over 80% on single milestones reach 38% at most when each one builds on the last ([SWE-Milestone, arXiv 2603.13428](https://arxiv.org/abs/2603.13428)).
- **A part can be split once more, and no deeper.** Whether an agent can solve a task is hard to tell in advance: with 0.5 for a guess, three agents that had read the repository scored 0.53 to 0.64 ([arXiv 2602.06948](https://arxiv.org/abs/2602.06948)). So the size is looked at again when the part is on. In one system for proofs, where every part is checked by a machine, splitting raised the share solved from 75% to 98.4% at two levels and to 98.7% at three ([Hilbert, arXiv 2509.22819](https://arxiv.org/abs/2509.22819)).
- **One yes for the whole plan.** Users of Claude Code reject 39% of plans and 3% of permission requests ([Anthropic](https://claude.com/blog/auto-mode-default-in-claude-code)), so the plan is where an answer changes something.
- **One builder, not a team.** Parallel subagents added one to five points at up to 3.8 times the cost ([arXiv 2611.33893](https://arxiv.org/abs/2611.33893)). Anthropic advises against "roles that mirror your org chart" ([source](https://claude.dev/blog/unhobbling-agent-harnesses/)).
- **One reviewer, not a row of them.** "We don't try to improve reviews by stacking on more reviewers" ([Anthropic](https://claude.dev/blog/how-the-claude-code-team-thinks-about-verification/)).
- **Security gets a look of its own.** The best of six agents wrote code that both worked and was secure in 25.1% of tasks that never mentioned security ([LSCBench, arXiv 2610.14766](https://arxiv.org/abs/2610.14766)).
- **It asks when it is in doubt.** With unclear tasks a separate doubt step solved 69.4%, against 54.8% without asking ([arXiv 2603.26233](https://arxiv.org/abs/2603.26233)).

**The parts**

- **Hidden checks are written by a session that does not build.** Tests written after faulty code catch fewer faults: "generating tests after faulty code significantly reduces fault detection effectiveness" ([arXiv 2607.05139](https://arxiv.org/abs/2607.05139)). A test designer that wrote its tests without seeing the code produced more accurate tests than a model that wrote them right after the code ([AgentCoder, arXiv 2312.13010](https://arxiv.org/abs/2312.13010)).
- **Verdicts come from something that ran.** In a benchmark with enforced roles, "Verifiers approve 49% of submissions that fail the deterministic grader" ([TeamBench, arXiv 2605.07073](https://arxiv.org/abs/2605.07073)). So no seat here passes or fails work by reading it, and there is no judge.
- **No personas.** "adding personas in system prompts does not improve model performance" ([arXiv 2311.10054](https://arxiv.org/abs/2311.10054)). A seat states its inputs, tools, rules and return shape.
- **No debate panel.** "Majority Voting alone accounts for most of the performance gains typically attributed to MAD" ([arXiv 2508.17536](https://arxiv.org/abs/2508.17536)). The devil's advocate is one pre-mortem pass, grounded in the document.
- **A fresh context for every check.** "A fresh reviewer does help, because it hasn't seen your reasoning", and "A reviewer that's asked to find problems will always find *something*." ([Claude Code best practices](https://code.claude.com/docs/en/best-practices)). So checkers run once, report in a fixed shape, and have no quota to fill.
- **Citations are checked against the page.** Deep-research agents keep their links valid and still "achieve only 39-77% factual accuracy" against the cited source ([arXiv 2605.06635](https://arxiv.org/abs/2605.06635)).
- **The toolkit proposes its own changes and never accepts them.** In one study of long-running agent loops, "Across 54 cycles a frontier agent claimed improvement every time, yet 56 percent had a measured delta of zero or below" ([arXiv 2607.25152](https://arxiv.org/abs/2607.25152)). So `improve` hands you a case, two scores and a diff.
- **Knowledge sits in focused playbooks.** Curated skills raised pass rates in [SkillsBench](https://arxiv.org/abs/2602.12670), and focused ones did better than exhaustive bundles.

## State and roadmap

State of 31 December 2026. The loop with its four questions is written and tested with cases.

**Not proven yet**

- The whole loop has not run on a real job, small or big.
- None of this is measured on real work. The numbers above are about the shape and not about this repository.
- `stark` and `karnak` are the newest seats and the least proven. Of the seats only `fury` has an eval case under its own name, and several playbooks have none yet.
- The case for the security check shows that the review starts. It cannot finish inside the sandbox of `claude plugin eval`.

**Next**

| What | Why | Done when |
| :--- | :--- | :--- |
| One small and one big real job through the loop | Cases use stand-ins, and only real work shows where the loop stops for no reason | both are merged, and what went wrong is fixed or an idea on the board |
| One improvement of this repository as a normal ticket | This way has cases but no real run | it ended in a pull request that names the passes before and after |
| Eval cases for the seats and playbooks without one | Nothing shows yet that they beat their absence | each has a case, is cut, or has its reason to stay without one written down |

**Later**

| What | What is open |
| :--- | :--- |
| Start by clock or event: the operator looks for work itself, such as a red default branch or waiting dependency updates | what may start without your word, and what only becomes an idea |
| Compare two or three approaches when the choice is really open, and have `challenge` attack every plan that is hard to undo, not only big ones | the signal that starts it, so that clear jobs stay short |
| Jira as a sheet of `tracker` | it is written when a project with Jira needs more than one new ticket. Until then `jira-task` writes the ticket |
| Hidden tests for a job in the background | how a card starts the separate session that writes them, since that one must never meet the build |
| Keep, narrow or drop the hidden tests | the operator reports after ten finished cards what they caught |

**Turned down**

| What | Why |
| :--- | :--- |
| A merge or an approval by an agent | that is the one step that stays with you |
| A judge, a debate panel, persona reviewers | a check that ran decides, see [the reasons](#why-it-is-shaped-this-way) |
| A chain of planner, architect, coder, debugger and documentation agents | they are steps of one builder and would only pass summaries to each other. `stark` is no link of such a chain: it is the whole builder, for a slice you want built outside your own session |
| Wrappers around `/code-review`, `/security-review` and `/deep-research` | Claude Code ships them |
| Splitting jobs by the board itself | it starts the parts before you have seen a plan |
| A card as the usual place for a job | you are at the machine when you ask, a question gets its answer faster there, and work for others already has a tracker. A card is for the job you want out of the way |
| Copying tasks between two trackers | a project has one home for its tasks, and two copies drift apart |
| A third level of parts | nearly all of the measured gain is in the first two, see [the reasons](#why-it-is-shaped-this-way) |
| The toolkit changing its own rules or checks unasked | what judges a change must not move with it |

This section is kept in step with the work: whoever finishes, adds or drops an item changes it here in the same pull request. Something turned down comes back only with new evidence and the owner's word.

## Measure it

`evals/` holds a small suite for [`claude plugin eval`](https://code.claude.com/docs/en/plugin-evals), which runs each case with the plugin and without it and reports the difference. Each run is a full Claude session on your own plan, so start with one case.

```sh
claude plugin eval . --case brief-from-request --runs 1
claude plugin eval . --scaffold
```

A part that does not beat the run without the plugin is a candidate for deletion, unless it decides or withholds something.

Cases come from real failures, rewritten so that nothing of the original remains. A case that cannot be rewritten stays in `evals-local/`, which git ignores, and runs with `--eval-dir evals-local --no-publish`. Without that flag a run you start from a shell can upload its report to your claude.ai account as a private page. Some cases seed their workspace with a script. Pass `--scaffold`, or they run in an empty workspace and fail.

## Install

In Claude Code:

1. `/plugin marketplace add lov3g00d/grimoire`
2. `/plugin install grimoire@grimoire`

Then `/grimoire:challenge` on any plan or note shows that it works. [`docs/install.md`](docs/install.md) has the two other ways, a folder or symlinks, the versions it was checked with, updates, and what differs on Windows. The operator is set up as [`hermes/README.md`](hermes/README.md#install) says.

## Use

A step runs when someone names it. A session also picks a playbook from its description, but that is a convenience and it misses requests that use other words. Start each step of the line by name.

```text
/brief add rate limiting to the upload endpoint
/challenge docs/briefs/0007-upload-limit.md
@agent-fury which versions of the framework have the streaming parser bug?
Jarvis, find out why the nightly build fails and fix it.
/retro
/improve "<the lesson that came back>" <evidence paths>
```

These are the names of a [linked install](docs/install.md#as-symlinks). With the plugin or the folder install every name carries the prefix: `/grimoire:brief`, `@agent-grimoire:fury`, and `grimoire:karnak` for the Agent tool and in an `Agent()` rule. Most bare slash names resolve there too. `/brief` does not, because Claude Code 2.1.347 has a command of its own with that name.

`karnak` is the one seat meant to run as a session of its own, apart from the session that builds. Start it outside the repository under test, give it the brief and the candidate by path, and keep kits out of the repository and out of its parent directory. [Keeping the builder and the QA seat apart](skills/acceptance-kit/references/separation.md) has two optional settings files that hold that line without a flag, and says what they do not hold.

## License

[MIT](LICENSE)
