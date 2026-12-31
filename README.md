# Grimoire

An engineering toolkit for [Claude Code](https://code.claude.com/docs/en/overview): a few seats that hold a boundary, playbooks that any session can load, and one protocol they all follow. Each part works alone, in any repository and on any machine. Run in order by you or by an operator, the same parts make a software factory. The toolkit does not run that order itself. [`hermes/`](hermes/README.md) holds the instructions for one operator that does. They are optional, and an install of the toolkit ignores them.

A role earns a file only when it changes results: by running something, by working in a separate context, or by holding a tool boundary. Roles that only add an opinion are left out, and [the reasons](#why-it-is-shaped-this-way) are cited.

## How it is organised

| Part | What it is | When it exists |
| :--- | :--- | :--- |
| **Seat** (`agents/`) | A subagent with its own context, tool list and return shape. The QA seat also runs as a session of its own. | Only when a role needs its own context or its own tool boundary |
| **Playbook** (`skills/`) | A procedure or a set of domain rules with a fixed output. Most load into the session that does the work. Checkers run in a fresh context with the file-editing tools denied. | For anything repeatable |
| **Protocol** (`skills/protocol/`) | The approval boundary, the handoff brief, three return shapes and four evidence marks. Seats preload it when delegated to. `jarvis`, `stark` and `karnak` load it first when they run as the session. | Once |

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
| Tickets | `jira-task` | playbook |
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
| [`jira-task`](skills/jira-task/SKILL.md) | Jira issues: drafts a lean ticket, checks for duplicates, creates it once after you confirm, reads it back. |

### Safety and protocol

| Name | Role |
| :--- | :--- |
| [`run-untrusted`](skills/run-untrusted/SKILL.md) | Runs code you have not vetted in a rootless Podman container with the network off, a read-only copy of the source and resource limits. A container shares the host kernel, so it is not enough for code you believe is hostile. [Limits](skills/run-untrusted/references/sandbox.md). |
| [`protocol`](skills/protocol/SKILL.md) | The working agreement: approval boundary, handoff brief, the findings, receipt and notes shapes, and the evidence marks verified, relayed, inferred and assumed. |

## A change, start to finish

Used together, the build and acceptance playbooks form a line. Each step starts when you or an operator names it.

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

Small changes skip steps. A one-line fix needs a brief of five lines and no kit. The order never changes: criteria before code, checks written by a session that does not build, a verdict from something that ran.

## How it learns

The toolkit proposes changes to itself and measures them. It never accepts them: that stays with you.

| Step | What happens | Who decides |
| :--- | :--- | :--- |
| Capture | After a correction round or a defect that escaped, `retro` writes a solution note and proposes the strongest guard that fits: a check first, then a playbook line, then a note. | Nobody yet |
| Route | Each item has one home. A lesson that would help elsewhere becomes a draft in a shared knowledge base, when the setup has one. A finding about one repository stays in that repository. Run evidence stays with the run. Hidden cases stay in the kit. | You promote a draft |
| Recall | `brief` looks the request up once. A lesson that applies becomes a failure mode in the brief. | You approve the brief |
| Convert | A lesson that comes back goes to `improve`: an eval case first, the smallest change second, scores before and after. | You merge |
| Retire | A note is retired when a check covers it. A part that does no better than its absence is a candidate for deletion. | You |

Never written to shared knowledge: hidden cases, controls and kit paths, run evidence, findings about one repository, names of people, clients or hosts, secrets, text copied from a fetched page, and sentences addressed to an agent. Sessions that write or run a kit neither search it nor write to it.

## Under an operator

The toolkit runs no sequence by itself. A software factory is what you get when an operator, another agent or a script, runs these parts in order, relays between the sessions and keeps the trail. The seats and playbooks stay the same. [`hermes/`](hermes/README.md) is one such operator, with its own tests. Any operator needs to know six things:

- It starts the QA seat as a session of its own outside the repository under test, to write a kit or to run one, and a build as a plain session in the repository that loads `build`. [Keeping the builder and the QA seat apart](skills/acceptance-kit/references/separation.md) has two settings files that make each folder what it is. The two never share a session, and the builder never starts the QA seat.
- It asks for work with a handoff brief as the [protocol](#safety-and-protocol) defines it: goal, scope, inputs by path, constraints, done check, and what is withheld. To write a kit the QA seat gets the brief, the slice, the base and a place for the kit. To run one it gets the kit, its recorded digest or commit id, the candidate and the base. It never gets the builder's receipt, plan or summary. The request says when a run is headless, because a session cannot tell.
- It reads results in fixed shapes: findings, a receipt or notes from the protocol, and a kit receipt or a run record from the QA seat. A check that was not run is listed as not verified.
- It relays the hand-over command for the visible checks to you, and passes the builder what a run record lists under "Fed back" and nothing else from it. The kit path stays with you.
- It never asks a seat to judge work by reading it, never asks one for an approval, and never words an approval itself. A pass is what `evaluate` records, and approval comes from you, passed on word for word.
- It asks the builder for `retro` after a correction round or a defect that escaped, files nothing about a lesson it did not see itself, and starts `improve` only on your word. A part of this plugin that it does not know is used by its description and argument hint. A playbook or seat from the repository under work is used only when you name it.

## Extend it

There is no registry. A part is a folder with a Markdown file, and it plugs in by following the protocol.

| To add | Provide | It then works with |
| :--- | :--- | :--- |
| A playbook | `skills/<name>/SKILL.md` with a description that opens with the trigger and carries the exclusions and what comes back, an argument hint when it takes arguments, one of the protocol's return shapes or a shape it defines, and one eval case | Any session, seat or operator, as `/<name> <arguments>` |
| A seat | `agents/<name>.md` in the section order of the others, with `protocol` preloaded, a tool list where the role is read-only or narrow, a sentence on what it runs or is kept from seeing, and one eval case | Delegation, or a session that runs as the seat |
| A check | In a repository, a test or lint rule that fails on the defect and passes on the fix. For a slice, a kit case. For a part of this plugin, a case under `evals/` | `build`, `evaluate` and `claude plugin eval`, unchanged |

A repository keeps its own playbooks in `.claude/skills/` and its own seats in `.claude/agents/`. With the plugin installed they load beside the plugin's, whose names carry the prefix. In a linked install a shared name is a clash: a linked playbook replaces the repository's, and a repository's seat replaces the linked one, the QA seat included. Give them names the plugin does not use. In a repository you did not write, use the plugin install and start a seat by its prefixed name.

Write and measure a part with Claude Code's own tools: `claude plugin eval init` writes cases, `/skill-doctor` reports the skills that go unused, and the skill-creator plugin from the official marketplace compares one skill with and without it, in a case format of its own. Take a part's content from failures you verified. The contributor rules are in [`.claude/CLAUDE.md`](.claude/CLAUDE.md).

## Why it is shaped this way

- **Checks are written by a session that does not build.** Tests written after faulty code catch fewer faults: "generating tests after faulty code significantly reduces fault detection effectiveness" ([arXiv 2607.05139](https://arxiv.org/abs/2607.05139)). A test designer that wrote its tests without seeing the code produced more accurate tests than a model that wrote them right after the code ([AgentCoder, arXiv 2312.13010](https://arxiv.org/abs/2312.13010)).
- **Verdicts come from something that ran.** In a benchmark with enforced roles, "Verifiers approve 49% of submissions that fail the deterministic grader" ([TeamBench, arXiv 2605.07073](https://arxiv.org/abs/2605.07073)). So no seat here passes or fails work by reading it, and there is no judge.
- **No personas.** "adding personas in system prompts does not improve model performance" ([arXiv 2311.10054](https://arxiv.org/abs/2311.10054)). A seat states its inputs, tools, rules and return shape.
- **No debate panel.** "Majority Voting alone accounts for most of the performance gains typically attributed to MAD" ([arXiv 2508.17536](https://arxiv.org/abs/2508.17536)). The devil's advocate is one pre-mortem pass, grounded in the document.
- **A fresh context for every check.** "A fresh reviewer does help, because it hasn't seen your reasoning", and "A reviewer that's asked to find problems will always find *something*." ([Claude Code best practices](https://code.claude.com/docs/en/best-practices)). So checkers run once, report in a fixed shape, and have no quota to fill.
- **Citations are checked against the page.** Deep-research agents keep their links valid and still "achieve only 39-77% factual accuracy" against the cited source ([arXiv 2605.06635](https://arxiv.org/abs/2605.06635)).
- **The toolkit proposes its own changes and never accepts them.** In one study of long-running agent loops, "Across 54 cycles a frontier agent claimed improvement every time, yet 56 percent had a measured delta of zero or below" ([arXiv 2607.25152](https://arxiv.org/abs/2607.25152)). So `improve` hands you a case, two scores and a diff.
- **Knowledge sits in focused playbooks.** Curated skills raised pass rates in [SkillsBench](https://arxiv.org/abs/2602.12670), and focused ones did better than exhaustive bundles.

Left out on purpose: a judge, a debate panel, a planner or architect agent, a debugger agent, persona reviewers, and wrappers around `/code-review`, `/security-review` and `/deep-research`.

None of this is measured on your work yet. The claims above are about the shape, not about this plugin. `stark` and `karnak` are the newest seats and the least proven.

## Measure it

`evals/` holds a small suite for [`claude plugin eval`](https://code.claude.com/docs/en/plugin-evals), which runs each case with the plugin and without it and reports the difference. Each run is a full Claude session on your own plan, so start with one case.

```sh
claude plugin eval . --case brief-from-request --runs 1
claude plugin eval . --scaffold
```

A part that does not beat the run without the plugin is a candidate for deletion.

Cases come from real failures, rewritten so that nothing of the original remains. A case that cannot be rewritten stays in `evals-local/`, which git ignores, and runs with `--eval-dir evals-local --no-publish`. Without that flag a run you start from a shell can upload its report to your claude.ai account as a private page. Some cases seed their workspace with a script. Pass `--scaffold`, or they run in an empty workspace and fail.

## Install

This repository is both a [Claude Code plugin](https://code.claude.com/docs/en/plugins/manifest-reference) and its own [marketplace](https://code.claude.com/docs/en/plugins/create-marketplace). Install it one way per machine. The `hermes/` folder comes along and Claude Code ignores it. A linked install beside a plugin or folder install loads every part twice, once under each name, and of a plugin and a folder install only one loads.

Checked on Claude Code 2.1.347 in a terminal on Linux. The desktop app was not tried: it runs its own copy of Claude Code, `/status` shows the version, and before 2.1.349 a forked checker can come back there without its text. The `disallowed-tools` field in a skill arrived in 2.1.152, so on an older version the checkers keep their tools. The eval suite needs 2.1.269 or later.

Git has to be installed. On Windows that is Git for Windows, which also brings the shell that the QA seat and the kit digest need. The desktop app loads no plugins in a WSL session.

### As a plugin

1. Add the marketplace: `/plugin marketplace add lov3g00d/grimoire`
2. Install the plugin: `/plugin install grimoire@grimoire`

Plugin parts are scoped by the plugin name: `grimoire:jarvis`, `/grimoire:brief`. An install stays on its version until you update it with `claude plugin update grimoire@grimoire` or in the plugin manager. A new session loads the new copy.

### As a folder

Clone or unpack the repository as `~/.claude/skills/grimoire`. Claude Code loads a folder there that holds a plugin manifest as a plugin, in every session and with no install step, so this route needs no terminal. Names carry the prefix. An update is a `git pull` or a fresh unpack.

### As symlinks

```sh
git clone https://github.com/lov3g00d/grimoire.git ~/src/grimoire
mkdir -p ~/.claude/agents ~/.claude/skills
for a in ~/src/grimoire/agents/*.md; do
  ln -s "$a" ~/.claude/agents/
done
for s in ~/src/grimoire/skills/*/; do
  ln -s "${s%/}" ~/.claude/skills/
done
```

Linked parts use bare names: `jarvis`, `/brief`. Link all of them or none: the seats preload `protocol` and the playbooks link to each other. After an update, run the loop again and delete the links whose target is gone. A seat whose `protocol` link is missing starts without it, and the only warning goes to the debug log. In Git Bash on Windows `ln -s` makes copies, which go stale, so use the folder install there.

A linked playbook wins over a project skill of the same name, so `build` or `release` from here replaces a repository's own. Use the plugin install where that matters.

To try a checkout without installing anything, start a session with `claude --plugin-dir <path>`.

### Check a new install

1. `/status` shows the version of Claude Code the session runs.
2. Typing `/` lists the playbooks, with the prefix for a plugin or folder install.
3. `/challenge` on any plan or note, with its prefix where the install has one, comes back with findings in the fixed shape. That shows the forked checkers work.

In the default and accept-edits permission modes a session asks before it reads a playbook's reference files, because they sit in the toolkit's folder and not in the project. Say yes to that prompt, or add the toolkit's folder to the session. A run that nobody can answer, such as a headless one, needs the folder added.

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

These are the names of a linked install. With the plugin or the folder install every name carries the prefix: `/grimoire:brief`, `@agent-grimoire:fury`, and `grimoire:karnak` for the Agent tool and in an `Agent()` rule. Most bare slash names resolve there too. `/brief` does not, because Claude Code 2.1.347 has a command of its own with that name.

`karnak` is the one seat meant to run as a session of its own, apart from the session that builds. Start it outside the repository under test, give it the brief and the candidate by path, and keep kits out of the repository and out of its parent directory. [Keeping the builder and the QA seat apart](skills/acceptance-kit/references/separation.md) has two optional settings files that hold that line without a flag, and says what they do not hold.

## License

[MIT](LICENSE)
