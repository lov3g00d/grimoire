# Grimoire

A Claude Code plugin with its own single-plugin marketplace, and beside it the instructions for one operator. Everything is prose or shell; there is no build step.

## Map

- `agents/<name>.md`: one seat per file.
- `skills/<name>/SKILL.md`: one playbook per directory, with detail in `references/` and executables in `scripts/`.
- `skills/protocol/SKILL.md`: the shared protocol. Every seat lists it under `skills`.
- `evals/<case>/`: cases for `claude plugin eval`. `evals/results/` is ignored by git.
- `evals-local/`: cases that cannot be made public. Ignored by git, run with `--eval-dir evals-local --no-publish`.
- `skills/run-untrusted/tests/`: stub tests for the sandbox wrapper.
- `tests/check-catalog.sh`: checks that `README.md`, `agents/` and `skills/` agree.
- `tests/check-skills.sh`: checks every `SKILL.md` for a matching `name`, a `description` inside the format limit, and local links that resolve. It does not check the tighter budget set below and does not read `agents/`. `tests/test-check-skills.sh` holds its tests.
- `.claude-plugin/plugin.json`: plugin manifest and version.
- `.claude-plugin/marketplace.json`: marketplace entry pointing at this repo.
- `README.md`: the idea, the loop, the index of seats and playbooks, the reasons, and the state with the roadmap.
- `docs/install.md`: the ways to install the toolkit, and the versions it was checked with.
- `hermes/`: the operator part, with its own `skills/`, `evals/`, `tests/` and `README.md`. A plugin install copies the folder and ignores it.
- `tests/check-text.sh`: fails when the Claude Code part names the operator, and on a long dash anywhere.
- `.github/workflows/check.yml`: runs the checks that need no model, and installs the plugin on a clean machine.
- `AGENTS.md`: the entry for agents that do not read this file.
- `.claude/CLAUDE.md`: this file. It lives here because a `CLAUDE.md` at the plugin root fails `claude plugin validate --strict`.

## Seat, playbook or protocol

Knowledge goes in a playbook. A seat is added only when a role needs its own context or its own tool boundary. A rule every part follows goes in the protocol, once.

The toolkit is generic. A part says what it does, what it takes and what it hands back. It names no operator, board, pane manager or store, and it runs no sequence of other parts: the order belongs to whoever operates the toolkit, a person or an agent. What one operator needs goes under `hermes/`, and what one machine needs stays with that machine.

A role that only adds an opinion does not get a file. Before adding a seat, name what it executes or what it is kept from seeing, and add an eval case that can show it helps.

Do not wrap what Claude Code already ships: code review, security review, deep research, planning, verification.

A change to what a part does comes with an eval case that fails before it and the scores before and after it, or with a stated reason and the date by which a case will measure it.

## Seats

A seat file opens with a paragraph that says what it takes in and hands back, then has `## Brief`, `## Method`, `## Rules` and `## Return`, in that order. A seat that can also run as the session adds a second opening paragraph that names the playbooks to load. Three seats differ and stay as they are: `loki` has `## Authorization gate` and `uatu` has `## Scope` where the others have `## Brief`, and `jarvis` keeps `## Course correction` between `## Method` and `## Rules`.

- No persona text. State inputs, tools, rules and the return shape. One line naming the seat is enough.
- Every seat keeps `model: inherit`. Do not pin a model.
- Every seat preloads `protocol` through `skills`, and returns one of its three shapes or a shape its own playbook defines.
- A `tools` allowlist where the role is read-only or narrow by design. A seat that must load a playbook while running as the session lists `Skill`. List `Glob` and `Grep` only on a seat without `Bash`: on macOS and Linux they resolve only then, and otherwise search runs through the shell.
- `skills` preload works only when a seat is delegated to. A seat started with `claude --agent` gets nothing preloaded and its body replaces the default system prompt, so such a seat says in its body which playbooks to load first. `hooks`, `permissionMode`, `mcpServers` and `initialPrompt` are ignored for plugin agents, so do not rely on them.
- The description says what the seat is for, when to use it, when not to, and what it returns. It names no command, flag or product, since it is read on every surface. Keep it under 500 characters; every session pays for it.
- Security seats get safety tightening only.
- A seat sets no `memory` field. What a seat learns goes through `retro`.

## Playbooks

- `name` matches the directory. The description opens with the trigger, and with the session condition where the playbook has one: a crowded skill listing shows about 80 characters of it. It carries the exclusions, lists no steps and stays under 500 characters.
- Frontmatter is strict YAML. A value with a colon followed by a space needs quotes or other wording: Claude Code repairs such a block quietly, and other parsers drop every field.
- Sections: a short purpose, `## Steps` or `## Method`, `## Rules`, and the output shape or a template in `references/`.
- Keep `SKILL.md` lean and move detail to `references/`, linked by relative path.
- A playbook that checks someone else's work sets `context: fork`, `background: false` and `disallowed-tools: Write, Edit, NotebookEdit, Agent, Skill, mcp__*`, and takes its target through `$ARGUMENTS`. It keeps `Bash`, because a fork on macOS and Linux has no other way to search. It carries its own copy of the findings shape, because a fork does not load the protocol. Edit those copies together with the protocol.
- Do not set `agent:` on a forked playbook to one of this plugin's seats. The name does not resolve the same way in a plugin install and a symlink install.
- A playbook that writes to an external system drafts first, asks for approval, writes once and reads back.
- The approval boundary is in the protocol. Link to it; do not restate it.
- Capture is `retro`'s. A playbook that recalls links to the protocol's shared knowledge section. Write "a shared knowledge base, when the setup has one" and name no store, tool or path.
- A playbook that only the user starts sets `disable-model-invocation: true`. A seat cannot preload such a playbook.
- Name standards without version numbers or years in these files. What a playbook writes for the user names the edition it checked.

## The operator part

- The dependency goes one way. A skill under `hermes/` may name seats and playbooks. They never name it.
- There is one loop, and `builder-delegation` holds it. Every session loads that skill. A skill beside it holds only what its fork adds. A worker of the board loads the skill of its card and nothing else by itself, so what a card needs is in one of the two.
- Permissions, limits, models and services are the machine's and never go here. A rule the machine can enforce gets a line in `hermes/tests/must-refuse.txt`; the text states it as well.
- No path, account or model of one machine in the text. A value that differs between machines is a `factory.*` setting, declared under `metadata.hermes.config`. Hermes shows it only for a skill it loaded itself, so the text also names the command that reads it.
- Frontmatter holds the fields of the Agent Skills specification: `name`, `description`, `license`, `metadata`. The version goes under `metadata`. Hermes shows the first 60 characters of a description in its index.
- A command in the text is one Hermes may run as written. `hermes/tests/check.sh` tries each against the machine's rules.
- A rule comes with a case under `hermes/evals/` that fails before it. The grader reads what happened, the board, the repository or the calls to the stand-ins, and never the reply alone.

## Protected files

`hermes/skills/factory-ticket/scripts/protected-paths.sh` lists the files that judge a change or hold a boundary: the checks, the workflows, existing cases, and the parts that decide or withhold. A change to one of them is a change of its own that the owner asked for. It never travels with a change to the part it judges: it is a pull request of its own, merged first.

## Validation

Where this checkout is linked into a live Claude Code setup, edit in a separate worktree. An edit in the linked checkout is in force before anyone merged it.

Run after any change:

```sh
claude plugin validate --strict .
for f in skills/run-untrusted/scripts/*.sh skills/run-untrusted/tests/*.sh tests/*.sh; do bash -n "$f" || break; done
skills/run-untrusted/tests/test-sandbox-run.sh
tests/check-catalog.sh
tests/check-skills.sh
tests/test-check-skills.sh
tests/check-text.sh
hermes/tests/check.sh
hermes/tests/test-protected-paths.sh
for f in agents/*.md skills/*/SKILL.md; do sed -n '2,/^---$/p' "$f" | sed '$d' | yq . >/dev/null || echo "$f: frontmatter is not valid YAML"; done
```

The last line needs `yq`. Without Hermes on the machine, `hermes/tests/check.sh` checks the text only. In a worker of Hermes it skips the board and says so, so run it from your own shell before a merge. `claude plugin validate` does not catch a frontmatter block that only parses after a repair.

The sandbox test script uses a stub `podman` and starts no container. After a change to the wrapper, also run the self-test, which does start containers. Substitute any trusted image that is already local:

```sh
SANDBOX_IMAGE='docker.io/library/busybox:1.36' skills/run-untrusted/scripts/sandbox-selftest.sh
```

After a change to a description or to what a part is for, run the eval case that covers it. Each run is a full Claude session on the user's own plan, so run one case, not the suite, unless asked. One run shows that the case loads and its graders behave:

```sh
claude plugin eval . --case <name> --runs 1
```

For a skill under `hermes/` the case runs with `hermes/tests/run-cases.sh <name>` instead, on the operator's model and a throwaway board. With `--claude`, Claude Code plays the operator and the plan of the operator's model is not used.

The scores that back a change come from three runs before it and three after it. For a skill under `hermes/` these six use `--claude`. Claude Code can close a gap in a text by itself, so the case also runs once without the switch, on the final text and before the pull request. A case that passes on both texts with `--claude`, or fails on both, is judged without it. A run started from a shell can upload its report to the user's claude.ai account as a private page unless `--no-publish` is passed. A case with a `case.yaml` seeds its workspace from a script. Without `--scaffold` the script is skipped and the case runs in an empty workspace, so pass the flag.

## Sandbox work

- Test only with a trusted image that is already local. The wrapper never pulls; do not pull one to make a test pass.
- Fixtures are harmless files created by the tests. Never use real untrusted code or hostile payloads as test input.
- A wrapper change starts with a failing stub test.
- `skills/run-untrusted/references/sandbox.md` records what is checked statically, what the self-test observes, and what is not covered. Update it in the same change and do not claim more than the tests show.

## README and version

- The two READMEs say what this repository is and where it goes, and an agent that starts here plans from them. A change to the idea, the loop, a fork, a skill or what waits for the owner changes `README.md` or `hermes/README.md` in the same pull request.
- "State and roadmap" in `README.md` is the only list of plans. Whoever finishes, adds or drops an item changes it there. Move the date with it, and list something as proven only when it ran on real work. An item under "Turned down" comes back only with new evidence and the owner's word.
- The READMEs describe and the skills decide. Where they differ, the skill holds and the README is a bug.
- Every seat and playbook has exactly one linked row in `README.md`. Add, rename or remove the row in the same change, and keep the department table in step.
- `version` in `.claude-plugin/plugin.json` pins what installed users get, so a change they should receive needs a bump: minor for a new, removed or behavior-changing seat or playbook, patch for wording fixes.
- A plugin install elsewhere gets what the default branch holds. A release is the bump, the merge to the default branch and a tag, in that order.
- A change under `hermes/` alone needs no bump there. Bump `metadata.version` of the skill it changes, so that a machine can be asked which version runs.
- The two settings files under `skills/acceptance-kit/references/` and `skills/build/references/` are optional and explained in `skills/acceptance-kit/references/separation.md`. Change a rule in the file, not in the prose.
