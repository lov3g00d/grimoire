# Keeping the builder and the QA seat apart

Optional. An acceptance kit is worth something only while the session that builds cannot see it, and the QA seat is independent only while the builder cannot start it. Two settings files hold both by folder. Neither needs a flag, and the desktop app reads the same settings files as the terminal. Whoever operates the toolkit decides whether to use them.

| Where | File | What it does |
| :--- | :--- | :--- |
| The QA root, one folder outside every repository, for example `~/kits` | [`qa-root-settings.json`](qa-root-settings.json), saved there as `.claude/settings.json` | Every session opened on that folder runs as the QA seat, with auto memory off, no connectors, no delegation and no messages from other sessions |
| Each repository under work | [`build-settings.json`](../../build/references/build-settings.json), saved there as `.claude/settings.local.json`, or merged into `.claude/settings.json` to share it | Every session opened there is a builder. Its file tools cannot open a kit or the transcript of a QA session, and it cannot start the QA seat or load the QA playbooks. Change the paths in the two `Read` rules when your QA root is another folder |

Kits are subfolders of the QA root, and their receipts and run records sit beside them. A QA session starts in the QA root and gets the brief and the candidate by path. It never starts in the repository, where the build settings would refuse it the kit.

```sh
cd ~/kits && claude "/acceptance-kit ~/src/shop/docs/briefs/0007-upload-limit.md 0007-slice-1 slice 1"
cd ~/src/shop && claude "/build slice 1 of docs/briefs/0007-upload-limit.md"
cd ~/kits && claude "/evaluate 0007-slice-1 <digest from the kit receipt> ~/src/shop main"
```

In the desktop app, open a session on the folder where the lines above use `cd`, give a QA session the repository by path in the request, and approve its reads. Do not use "Add folder" for the repository: an added folder also loads that repository's own skills and seats into the QA session. In a terminal, `claude --agent karnak --settings '{"autoMemoryEnabled": false}'` starts the QA seat from any other folder that is not the repository.

What this holds, and what it does not:

- Checked on Claude Code 2.1.347 in a terminal, for the linked and the plugin install and for a git worktree of the repository. In the desktop app, run the two checks at the end once.
- Each file works only for a session opened on the folder that holds it. A session on a kit folder inside the QA root is not the QA seat. A guard merged into `.claude/settings.json` does not reach a session on a subfolder of the repository. The local file does, except on Windows: open build sessions on the repository root there.
- Git ignores `.claude/settings.local.json` only after Claude Code has written one on that machine. Before that, add the line `.claude/settings.local.json` to the repository's `.git/info/exclude`, or the file turns up in every candidate copy.
- `Agent(karnak)` matches a linked seat and `Agent(grimoire:karnak)` the plugin's. Each matches only its own spelling, so the file lists both, and it does the same for the `Skill()` rules.
- The two `Read` rules stop the file tools from opening a kit and the transcripts of QA sessions, which Claude Code keeps under `~/.claude/projects/` in a folder named after the QA root. They do not cover every shell command, so keep the QA root out of the repository and out of its parent directory as well. A sandbox, or a build on another machine, is the stronger form.
- Tool memory is kept per repository and shared by its worktrees. A session on the QA root has a store of its own, and the file turns that off too, so nothing from a kit lands in tool memory.
- `mcp__ccd_*` is one of the patterns the desktop documentation gives for the tools the app adds to a session. Whether it stops a build session there from reading a QA session was not tried. In the app, ask a build session what another session did, and expect a refusal. The rule does nothing elsewhere.
- The `agent` key makes every session on the QA root the QA seat. Keep other work out of that folder.

Two checks, once per machine:

1. A session opened on the QA root, asked which tools it has, lists Read, Write, Edit, Bash and Skill.
2. A session opened on a repository that carries the build settings is refused when asked to read a file under the QA root.
