---
name: software-factory
description: Factory mode and Tier 2 builds, with kit, holdout and retro.
license: MIT
metadata:
  version: "0.8.0"
  hermes:
    tags: [acceptance, delivery, verification]
    related_skills: [builder-delegation, herdr-agent-relay]
    config:
      - key: factory.qa_root
        description: Folder outside every repository that holds the hidden tests
        default: "~/kits"
---

# Software factory

Factory mode adds independent acceptance to the `builder-delegation` build loop: freeze checks before implementation, keep the fixtures from the implementing builder, and run them on the result. Before adding a standing agent, name the gap, the distinct decision or evidence it owns, and why an existing role or deterministic check cannot cover it. Pilot optional specialists on a real task before making them permanent; keep one accountable writer per candidate so parallel reviews cannot race edits. If an additional code reviewer is warranted and approved under `builder-delegation`, give it a distinct question about risks or requirements the tests cannot resolve; do not duplicate the holdout.

Bundle required setup decisions once. In an attended run, advance through calibration, implementation, routine checks and evidence recording without asking the user to confirm each step. Post short milestones to the Factory card before long waits and as evidence arrives; use chat for real decisions, blockers, and one completion receipt. Bundle card creation and result recording with the task setup approval rather than asking separately for routine milestones. Interrupt for material scope or risk decisions, an actual trust or permission prompt, widening access, a separately gated action, or a blocker the bounded correction loop cannot resolve. On timeout, reconcile the original session and receipt before retrying so a late reply does not launch duplicate work. Aim for proactive intake and a resumable, exception-driven loop: automate routine coordination and evidence before expanding authority. Routing and verification are yours; research, planning, implementation and technical evaluation are the builder's. Quiet while attended is not permission for unattended execution. A scheduled scout, an unattended build and a release are different scopes; verify the active policy and obtain separate authorization for a new lane.

## Roles and handoffs

- **Operator:** one Hermes operator, the only coordinator. Picks the tier, writes the contract, relays prompts, checks the evidence and reports. Writes no code.
- **Builder:** one accountable attended builder that owns technical decisions and the implementation. It is Claude Code unless the user names another agent.
- **Specialists:** conditional. A subagent or named persona works under the builder on one scoped question, inside the builder's limits, and never sees the holdout. This skill does not authorize one: the builder's existing rules and the task must allow it. A persona is a domain label, not a workflow role or a second coordinator. Agent Teams are not the default.
- **Evaluator:** Tier 2 only. A separate builder conversation from the implementer that authors and freezes the checks: not one of the implementer's subagents and not a conversation that saw the implementation. It need not be a different model or a standing reviewer.
- **Checks:** the frozen suite and the project's gates decide pass or fail.
- **User:** product decisions and every consequential approval. Evidence informs an approval and never stands in for one.

Each handoff names who hands to whom, the artifact and its fingerprint (commit, diff digest or suite digest), what was left undone, and the approval status. Step 8 holds the rest.

## The builder's parts

The builder side runs the seats and playbooks of this repository, Grimoire, linked into Claude Code under bare names. Each part works alone and none runs another. This skill is what makes a factory of them: the order, the panes, the relays, the QA root and the trail are yours. These are the defaults for the roles above, not requirements of the method, and none of them is an approval. Grimoire calls the suite a kit. Where it is installed as a plugin, every name below carries the prefix `grimoire:`, and `/brief` works only in that form.

| Step | Who | Start | Returns |
| :- | :- | :- | :- |
| 1 Contract | builder | `/brief <request>` | a brief, `draft` until the user approves it |
| before 2, when the user wants it | builder | `/challenge <path to the brief>` | findings, advisory |
| 2 to 4 Cases, freeze, calibrate | QA seat in its own pane, opened in the QA root | `/acceptance-kit <path to the brief> <kit dir> [slice]` | kit receipt: path, digest or commit id, hand-over command, control verdicts |
| 5 Build | builder that has not seen the kit | `/build <brief> [slice]` | receipt: base, changed files, checks, not verified, needs approval |
| at 6, when the user wants a second review | builder | `/code-review`, and `/triage <report>` for scanner output | findings, advisory |
| 7 Holdout | QA seat in a fresh pane, opened in the QA root | `/evaluate <kit dir> <recorded digest or commit id> <path to the candidate> <base> <run number>` | run record: pass, fail or blocked |
| after a correction round or a defect found after acceptance | builder | `/retro`, with its receipt and the "Fed back" line quoted | receipt with a "Knowledge" line, a solution note, a proposed guard |
| on the user's word only | builder, in a worktree of the toolkit | `/improve <lesson> <evidence paths>` | the eval case first, then a receipt with both runs and the diff |

- Open a QA pane as `herdr-agent-relay` sets out for a new session, with the QA root as its directory, never the repository or a worktree of it. Open it in the Herdr session and workspace resolved for the repository under work, and address it by the pane ID the start returned. The pane that wrote a kit never runs it on a candidate, and neither QA pane is the builder's.
- The QA root is the folder in `factory.qa_root`, outside every repository. Its value stands below this text or in `hermes config get skills.config --json`. The two `Read` paths in the build settings name the same folder. When its `.claude/settings.json` sets `agent` to `karnak`, a session opened there is the QA seat with auto memory off, and it needs no agent argument. When the folder, the file or that key is missing, add the agent arguments `--agent karnak --settings '{"autoMemoryEnabled": false}'` and tell the user what is missing. Creating the folder or that file is the user's. Both settings files ship with Grimoire as optional references, `qa-root-settings.json` under `acceptance-kit` and `build-settings.json` under `build`, and `separation.md` beside the first says what they hold.
- A repository that carries Grimoire's build settings refuses its sessions the kit, the QA seat and the QA playbooks. That is why a QA pane never opens there. A refusal a build session reports is the guard at work: relay it and look for no other route.
- The QA seat calibrates before it freezes. Step 4 still applies after the kit receipt arrives: ask the same QA pane to verify the recorded digest or commit id, run every control from a copy of the frozen kit and verify it again. A receipt that reports no reference control has only shown that the kit can fail. Put that to the user before the build, since step 2 asks for a known-good reference.
- One kit per slice, as a subfolder of the QA root. The QA seat saves the kit receipt and each run record beside the kit directory. The kit path, the receipt and the records never go to the builder.
- The kit receipt carries a hand-over command that copies the visible checks into the candidate checkout. It changes files and names the kit path, so it is the user's to run. Check first that the destination does not exist yet; if it does, show the user what is there and do not relay the command. Relay it and wait. A reply is not proof of the copy: before you prompt the builder, compare the destination with the kit's `visible/` using `diff -qr` and confirm with `git status --porcelain -uall` that nothing else changed.
- To write a kit the QA seat gets the brief, the slice, the base and the kit directory. To run one it gets the kit directory, the recorded digest or commit id, the candidate by path, the base and the run number. It never gets the builder's receipt, plan or summary.
- From a run record the builder gets what is listed under "Fed back" and nothing else. A blocked run is a broken kit or environment, not a correction round.
- Say in the request when a run is headless. Without that the `build` playbook shows its plan and waits, which is the attended default here.
- A pass is what `/evaluate` recorded, for the candidate the record names. A change after it, a review fix included, needs a new run. No seat approves, and you never word an approval: pass the user's words on as given.
- Domain rules are playbooks the builder loads by itself (`iac`, `release`, `database`, `observability`, `defense`, `host`, `prose`). `jarvis` takes one long self-contained task and `fury` one research question, both under the builder. `/source-check <document>` after agent research and `/threat-model` before a risky brief are the builder's to run, both advisory. `loki` is the user's to start.

## When to Use

When `builder-delegation` routes a build to Tier 2, which is the default path for complex or risky builds, or when the user asks for factory mode. Tier 0 and Tier 1 work, tickets and improvement rounds do not load this skill. It needs a change a command can check. If a meaningful independent check is impossible, report factory acceptance as blocked; don't silently substitute ordinary review. For a setup question, distinguish installed skills (`skill_view`), configured `skills.auto_load`, and behavior observed in a fresh session. Describe prospective routing or classifiers as proposals until exercised; a discoverable skill is not an enforced gate. Before adding a remote decision advisor such as Jev, follow `references/decision-advisors.md`; a preview or shadow scaffold is not a live integration.

## Procedure

You write no code and change no file modes: authoring checks and running anything unvetted go to a builder under the existing rules. With a Grimoire kit, steps 2 to 4 and 7 are the QA seat's work, started as the table above shows. What follows is what you hold its result to, and the method when no Grimoire kit is in play.

1. **Contract.** Use the request as given when it is complete; ask the user only about an ambiguity that would change the result. Note the request, decisions, exclusions, risk and rollback, base commit, and the project's own required gates (tests, lint, build). The approved brief has to exist as a file before the kit is written, because both seats get it by path. When `/brief` returned it only as text, have the builder save it where the user agreed, outside the QA root. Use one local-only Hermes Kanban card per Factory task for observability: reuse a matching card or create it once at intake on the `software-factory` board. Leave it unassigned for attended work; the board is not permission to dispatch. Record milestones on that card as checks run, not only at delivery. Keep a separate run receipt for machine-checked evidence. See `references/kanban-run-tracking.md` for the workflow.
2. **Cases.** Have the evaluator builder prepare an external suite with a known-good reference, one faulty control per targeted defect, and expected verdicts. Before freezing, map each scored assertion to the brief. If a check assumes a file location, output convention, or supported format, disclose that constraint or relax the check before implementation; otherwise a valid solution can fail a hidden requirement. Include a passing case for any intentionally allowed variation, so the evaluator catches over-strict implementations as well as missing checks. For a bug fix, reproduce the bug on the original revision even if its tests pass. Give the implementer every requirement but not the fixtures. Use a fresh implementation conversation if the planner saw them.
3. **Freeze.** Include the brief, test adapter, fixtures, controls and expected verdicts in the read-only suite. Record the digest and recipe before implementation. For a self-contained suite of regular files: `(set -o pipefail; cd "$suite" && find . -type f -print0 | LC_ALL=C sort -z | xargs -0 sha256sum | sha256sum)`. Keep outputs and the recorded digest outside the suite. A kit written with `/acceptance-kit` reports its digest or commit id in the kit receipt: record that value and do not recompute it with another recipe.
4. **Calibrate.** Verify the recorded digest before and after calibration. Run frozen checks on controls using the same adapter as the candidate and fresh inputs. Check actual outcomes as well as exit codes. Good must pass; each bad one fails only its own cases. Any mismatch is blocked.
5. **Build.** Follow `builder-delegation`. Include the project's compatibility requirements in the plan review: a CLI can still print correct output after an internal refactor breaks callers of an importable function.
6. **Review.** Record `git rev-parse HEAD`, `git status --porcelain -uall`, staged and unstaged diff digests, and paths, modes and hashes of relevant untracked files. Exclude secrets. Check that existing tests are intact, rerun developer tests and record the ordinary verdict before seeing holdout results. If using a card, read the verdict back with `hermes kanban --board <board> show <id>`.
7. **Holdout.** Have the evaluator run the calibrated adapter on fresh scratch inputs and the project's required gates against that same candidate. For cases that mutate a checkout, copy only reviewed candidate inputs (including intended untracked deliverables), excluding `.git` at copy time; initialize disposable Git metadata only if the check needs it. Require the clean case to pass and the intended mutation to apply before counting a negative-case rejection; setup errors, timeouts, and a checker that fails everything are not catches. Verify suite and candidate fingerprints before and after each run. After an intentional correction, fingerprint the new candidate and repeat review and acceptance without changing the suite. If using a run-record checker, require a consistent base, candidate and suite fingerprints, ordinary review before holdout, and an observed result for every required gate. Calibrate it with drift, missing-gate, failed-gate and timeout controls so malformed or incomplete evidence cannot look like success. A passing receipt validates recorded evidence, not isolation, authorization or correctness outside the checked scope.
8. **Evidence.** Report to the user and any task card:
   - Base commit, changed files, diff and case digests
   - Builder agent and model
   - Review verdict, then result per case
   - Gates run, and any skipped with the reason
   - Corrections asked, and what was not checked
   - Role handoffs, current blocker or next action, and approval status; a card records approval but does not grant it

On resume, compare the live checkout and frozen suite against the recorded fingerprints, ordinary review verdict and holdout output before deciding what remains. A verified pass with unchanged inputs is still a pass even if the implementing builder never saw the holdout result or Git still shows uncommitted edits. Rerun the affected gates if inputs changed or the evidence is missing. Keep acceptance, local commit, and publication as distinct states; prepare only the next requested delivery step under the existing approval policy.

## Outcomes

- **Accept:** review accepted, every case and every required gate passed.
- **Reject:** the review, a case or a gate failed. Tell the builder the failing behaviour, never the case, and rerun from step 6. With a Grimoire kit that is what the run record lists under "Fed back". Two corrections at most, then the user decides.
- **Blocked:** the result cannot be trusted: a digest or the candidate state changed, the base commit moved, the checkout holds unrequested changes, a control mismatched, a case is wrong, or a required gate cannot run. Stop and tell the user; do not repair and continue.

## Learning loop

You carry lessons between runs. You do not judge or apply them.

- **Trigger.** After a correction round or a defect found after acceptance, ask the builder for `/retro`, with its receipt and the "Fed back" line quoted. A blocked run is a kit or environment fault: record it on the card, no retro. A QA pane never runs a retro.
- **Record.** Copy the receipt's "Knowledge" line, the proposed guard and any note or entry it names for retiring to the card. File no vault draft about something only the builder saw.
- **Queue.** A guard the user does not decide on the spot is parked. List the repository's guard cards first. If one names the same guard, comment there and tell the user that the lesson came back. Otherwise create it unassigned with `--initial-status blocked` and a title that starts with `guard:`. Close it with `accepted: <commit>` or `declined: <reason>`.
- **Before a run.** Tell the user which guards are open for the repository. Only those the user names enter the contract, by card id. `/brief` does the vault lookup, not you.
- **Repeat.** Only a lesson that came back, or a proposal the user picked in an improvement round, leads to `/improve`, and only on the user's word. For a lesson that came back, pass card ids and note paths, never a summary, relay the eval case it shows to the user and pass the answer on as given. For a picked proposal follow `factory-improvement` instead.
- **Close.** End the card's result with `rounds <n>; holdout caught <n>; retro <yes|no>; recalled <titles|none>; draft <title|none>; guard <proposed|added|declined|none>`. `holdout caught` counts cases that failed after your own review had accepted. `recalled` lists the entries the brief names under Context. At the tenth done card with these fields, tell the user what the hidden tests caught and how often a recalled entry was used, so that both can be kept, narrowed or dropped.
- **Limits.** You patch neither this skill nor a playbook: propose the line to the user. No holdout case name, input, assertion, control or kit path enters a card, your memory, a skill or a draft. A Grimoire part the table does not list is used by its description and argument hint. A playbook or seat from the repository under work is used only when the user names it.

## Pitfalls

- Separate evaluator and implementer contexts; a fresh conversation or worktree is not filesystem isolation when both run as the same user. If using a Claude Code `Read` deny for the holdout, from a session flag or from the repository's build settings, validate it in a fresh session against two harmless scratch files: an allowed direct Read must succeed and a direct Read of the denied file must return a permission error. Check both actual tool results, not just the agent's summary. Never probe the real holdout or try another tool after a denial. Report this as a direct-Read tripwire, not proof of isolation; avoid global hooks or permissions changes to simulate independence.
- Never weaken a case or skip a gate to make a build pass.
- Trust and permission prompts are the user's; never work around one.
- Run checks in scratch with least access and no network or credentials. A source scan or scrubbed environment is not isolation; report what was actually enforced, and keep advisory scans out of scored behavioral gates.
- Protect sensitive data: report only sanitized evidence. Record exact commands, tool versions, and candidate and suite fingerprints. A missing, skipped or untrusted required result is blocked, never accepted. An explicit scope change requires a new baseline and calibration.
- Never send repository content or task metadata to a hosted classifier without the user's explicit approval of the fields and provider terms; local preview is not consent.
- A pass shows these cases passed once, not that the change is correct. Ideas from StrongDM holdout scenarios, Anthropic eval guidance and NIST SP 800-218; no conformance claimed.

## Verification

Confirm each evidence item against observed output. Label retrospective checks and replays explicitly: validating an existing revision exercises the checks but cannot prove they were independent of implementation. Report a newly caught defect only if the ordinary verdict was ACCEPT and a valid holdout exposed a real failure; control failures and plan corrections do not count.
