# Grimoire

An engineering department for [Claude Code](https://code.claude.com/docs/en/overview), built for one person who runs a software factory: a few seats that hold a boundary, playbooks that any session can load, and one protocol they all follow.

A role earns a file only when it changes results: by running something, by working in a separate context, or by holding a tool boundary. Roles that only add an opinion are left out, and [the reasons](#why-it-is-shaped-this-way) are cited.

## How it is organised

| Part | What it is | When it exists |
| :--- | :--- | :--- |
| **Seat** (`agents/`) | A subagent with its own context, tool list and return shape. The QA seat also runs as a session of its own with `claude --agent`. | Only when a role needs its own context or its own tool boundary |
| **Playbook** (`skills/`) | A procedure or a set of domain rules with a fixed output. Most load into the session that does the work. Checkers run in a fresh context with the file-editing tools denied. | For anything repeatable |
| **Protocol** (`skills/protocol/`) | The approval boundary, the handoff brief, three return shapes and four evidence marks. Seats preload it when delegated to. `stark` and `karnak` load it first when they run as the session. | Once |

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

### The factory line

| Name | Role |
| :--- | :--- |
| [`brief`](skills/brief/SKILL.md) | Turns a request into an approved brief: goal, scope, criteria a check can decide, failure modes, and slices small enough to review. |
| [`acceptance-kit`](skills/acceptance-kit/SKILL.md) | Writes the checks that decide whether one slice meets its brief, before the code: visible checks for the builder, hidden holdout cases, controls that prove the kit can fail, and a freeze. |
| [`build`](skills/build/SKILL.md) | Builds one slice, or fixes a bug reproduction-first: plan, smallest diff, visible checks with their output, a receipt. |
| [`evaluate`](skills/evaluate/SKILL.md) | Runs a frozen kit against a candidate and writes the run record. The verdict is read from the exit status and the per-case lines. |
| [`retro`](skills/retro/SKILL.md) | Writes back what a piece of work taught: a solution note, a check that would catch it next time, one proposed memory entry. |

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

```text
request
  -> brief           you approve it
  -> challenge       optional, before anything is built on the plan
  -> acceptance-kit  one per slice, written by karnak in its own session, then frozen
  -> build           your session or a delegate, from the brief; the visible checks sit in the repository
  -> evaluate        karnak in a fresh session; verdict from what the kit's command returns
  -> /code-review    advisory
  -> merge           yours
  -> retro           when something went wrong on the way
```

Small changes skip steps. A one-line fix needs a brief of five lines and no kit. The order never changes: criteria before code, checks written by a session that does not build, a verdict from something that ran.

## Under an operator

The seats and playbooks are the same when another agent or a script relays for you. An operator in front of Claude Code needs to know five things:

- It starts the QA seat as a session of its own, `claude --agent karnak`, to write a kit or to run one. It starts a build as a plain session that loads `build`. The two never share a session, and the builder never starts the QA seat.
- It asks for work with a handoff brief as the [protocol](#safety-and-protocol) defines it: goal, scope, inputs by path, constraints, done check, and what is withheld. To write a kit the QA seat gets the brief, the slice, the base and a place for the kit. To run one it gets the kit, its recorded digest or tag, the candidate and the base. It never gets the builder's receipt, plan or summary. The request says when a run is headless, because a session cannot tell.
- It reads results in fixed shapes: findings, a receipt or notes from the protocol, and a kit receipt or a run record from the QA seat. A check that was not run is listed as not verified.
- It places the kit's visible checks in the repository before a build, and passes the builder what a run record lists under "Fed back" and nothing else from it. The kit path stays with you.
- It never asks a seat to judge work by reading it, never asks one for an approval, and never words an approval itself. A pass is what `evaluate` records, and approval comes from you, passed on word for word.

## Why it is shaped this way

- **Checks are written by a session that does not build.** Tests written after faulty code catch fewer faults: "generating tests after faulty code significantly reduces fault detection effectiveness" ([arXiv 2607.05139](https://arxiv.org/abs/2607.05139)). A test designer that wrote its tests without seeing the code produced more accurate tests than a model that wrote them right after the code ([AgentCoder, arXiv 2312.13010](https://arxiv.org/abs/2312.13010)).
- **Verdicts come from something that ran.** In a benchmark with enforced roles, "Verifiers approve 49% of submissions that fail the deterministic grader" ([TeamBench, arXiv 2605.07073](https://arxiv.org/abs/2605.07073)). So no seat here passes or fails work by reading it, and there is no judge.
- **No personas.** "adding personas in system prompts does not improve model performance" ([arXiv 2311.10054](https://arxiv.org/abs/2311.10054)). A seat states its inputs, tools, rules and return shape.
- **No debate panel.** "Majority Voting alone accounts for most of the performance gains typically attributed to MAD" ([arXiv 2508.17536](https://arxiv.org/abs/2508.17536)). The devil's advocate is one pre-mortem pass, grounded in the document.
- **A fresh context for every check.** "A fresh reviewer does help, because it hasn't seen your reasoning", and "A reviewer that's asked to find problems will always find *something*." ([Claude Code best practices](https://code.claude.com/docs/en/best-practices)). So checkers run once, report in a fixed shape, and have no quota to fill.
- **Citations are checked against the page.** Deep-research agents keep their links valid and still "achieve only 39-77% factual accuracy" against the cited source ([arXiv 2605.06635](https://arxiv.org/abs/2605.06635)).
- **Knowledge sits in focused playbooks.** Curated skills raised pass rates in [SkillsBench](https://arxiv.org/abs/2602.12670), and focused ones did better than exhaustive bundles.

Left out on purpose: a judge, a debate panel, a planner or architect agent, a debugger agent, persona reviewers, and wrappers around `/code-review`, `/security-review` and `/deep-research`.

None of this is measured on your work yet. The claims above are about the shape, not about this plugin. `stark` and `karnak` are the newest seats and the least proven.

## Measure it

`evals/` holds a small suite for [`claude plugin eval`](https://code.claude.com/docs/en/plugin-evals), which runs each case with the plugin and without it and reports the difference. Each run is a full Claude session on your own plan, so start with one case.

```sh
claude plugin eval . --case brief-from-request --runs 1
claude plugin eval .
```

A part that does not beat the run without the plugin is a candidate for deletion.

## Install

This repository is both a [Claude Code plugin](https://code.claude.com/docs/en/plugins-reference) and its own [marketplace](https://code.claude.com/docs/en/plugin-marketplaces).

Checked on Claude Code 2.1.347. The `disallowed-tools` field in a skill arrived in 2.1.152, so on an older version the checkers keep their tools. The eval suite needs 2.1.269 or later.

### As a plugin

1. Add the marketplace: `/plugin marketplace add lov3g00d/grimoire`
2. Install the plugin: `/plugin install grimoire@grimoire`

Plugin parts are scoped by the plugin name: `grimoire:jarvis`, `/grimoire:brief`.

### As symlinks

```sh
git clone git@github.com:lov3g00d/grimoire.git ~/Projects/personal/grimoire
mkdir -p ~/.claude/agents ~/.claude/skills
for a in ~/Projects/personal/grimoire/agents/*.md; do
  ln -s "$a" ~/.claude/agents/
done
for s in ~/Projects/personal/grimoire/skills/*/; do
  ln -s "$s" ~/.claude/skills/
done
```

Linked parts use bare names: `jarvis`, `/brief`. Link all of them or none: the seats preload `protocol` and the playbooks link to each other. After an update, run the loop again and delete the links whose target is gone. A seat whose `protocol` link is missing starts without it, and the only warning goes to the debug log.

A linked playbook wins over a project skill of the same name, so `build` or `release` from here replaces a repository's own. Use the plugin install where that matters.

To try a checkout without installing anything, start a session with `claude --plugin-dir <path>`.

## Use

```text
/brief add rate limiting to the upload endpoint
/challenge docs/briefs/0007-upload-limit.md
@agent-fury which versions of the framework have the streaming parser bug?
Jarvis, find out why the nightly build fails and fix it.
```

These are the names of a linked install. With the plugin installed, or loaded with `--plugin-dir`, a mention carries the prefix: `@agent-grimoire:fury`.

```sh
claude --agent karnak "/acceptance-kit docs/briefs/0007-upload-limit.md ~/kits/0007-slice-1 slice 1"
claude "/build slice 1 of docs/briefs/0007-upload-limit.md"
claude --agent karnak "/evaluate ~/kits/0007-slice-1 <digest from the kit receipt> . main 1"
```

Two kinds of deny rule back the separation of builder and QA. Keep them in a settings file and start every build session with it, for example `claude --settings ~/.claude/build-session.json`:

```json
{ "permissions": { "deny": ["Agent(karnak)", "Agent(grimoire:karnak)", "Read(~/kits/**)"] } }
```

- The `Agent` rules stop the builder from starting the QA seat. `Agent(karnak)` matches a linked seat and `Agent(grimoire:karnak)` the plugin's. Each matches only its own spelling, which was checked on 2.1.347.
- `Read(~/kits/**)` stops the builder's file tools from opening a kit. It does not cover every shell command, so keep kits out of the repository and out of its parent directory as well.

## License

[MIT](LICENSE)
