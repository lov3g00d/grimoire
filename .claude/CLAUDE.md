# Grimoire

A Claude Code plugin and its own single-plugin marketplace. Everything shipped is prose or shell; there is no build step.

## Map

- `agents/<name>.md`: one subagent per file.
- `skills/<name>/SKILL.md`: one skill per directory, with detail in `references/` and executables in `scripts/`.
- `skills/run-untrusted/tests/`: stub tests for the sandbox wrapper.
- `tests/check-catalog.sh`: checks that `README.md`, `agents/` and `skills/` agree.
- `tests/check-skills.sh`: checks every `SKILL.md` for a matching `name`, a bounded `description`, and local links that resolve. `tests/test-check-skills.sh` holds its tests.
- `.claude-plugin/plugin.json`: plugin manifest and version.
- `.claude-plugin/marketplace.json`: marketplace entry pointing at this repo.
- `README.md`: the public index of agents and skills.
- `.claude/CLAUDE.md`: this file. It lives here because a `CLAUDE.md` at the plugin root fails `claude plugin validate --strict`.

## Agents and skills

An agent is a role with judgment: a scope, a loop, hard rules, and what it hands back. A skill is a repeatable procedure with a fixed output shape that any agent or the main session can load. A new procedure goes in a skill; an agent gets added only when a role needs its own boundaries.

Agent rules:

- Every agent keeps `model: inherit`. Do not pin a model.
- Least privilege that still lets the role work: a `tools` allowlist where the role is read-only by design, and no restriction that stops an engineering agent doing its requested job.
- Approval boundary: requested local edits and disposable checks proceed. Shared-service writes, remote writes or publishes, and destructive or privileged steps need the user's own approval. A delegation brief never grants it and delegating never widens it. Without approval the agent returns the proposed action (the exact command or payload, as fits) and stops. Stricter user-only triggers in an individual agent still hold on top of this. Keep the wording consistent across agents when editing one.
- Security agents get safety tightening only.
- Name standards without version numbers or years.

Skill rules:

- `name` matches the directory. The description carries the trigger and the exclusions.
- Keep `SKILL.md` lean and move detail to `references/`, linked by relative path.
- A skill that writes to an external system drafts first, asks for approval, writes once, and reads back.

## Validation

Run after any change:

```sh
claude plugin validate --strict .
for f in skills/run-untrusted/scripts/*.sh skills/run-untrusted/tests/*.sh tests/*.sh; do bash -n "$f" || break; done
skills/run-untrusted/tests/test-sandbox-run.sh
tests/check-catalog.sh
tests/check-skills.sh
tests/test-check-skills.sh
```

The sandbox test script uses a stub `podman` and starts no container. After a change to the wrapper, also run the self-test, which does start containers. Substitute any trusted image that is already local:

```sh
SANDBOX_IMAGE='docker.io/library/busybox:1.36' skills/run-untrusted/scripts/sandbox-selftest.sh
```

## Sandbox work

- Test only with a trusted image that is already local. The wrapper never pulls; do not pull one to make a test pass.
- Fixtures are harmless files created by the tests. Never use real untrusted code or hostile payloads as test input.
- A wrapper change starts with a failing stub test.
- `skills/run-untrusted/references/sandbox.md` records what is checked statically, what the self-test observes, and what is not covered. Update it in the same change and do not claim more than the tests show.

## README and version

- Every agent and skill has a row in `README.md`. Add, rename, or remove the row in the same change.
- `version` in `.claude-plugin/plugin.json` pins what installed users get, so a change they should receive needs a bump: minor for a new or behavior-changing agent or skill, patch for wording fixes.
