# Install

This repository is both a [Claude Code plugin](https://code.claude.com/docs/en/plugins/manifest-reference) and its own [marketplace](https://code.claude.com/docs/en/plugins/create-marketplace). Install it one way per machine. The `hermes/` folder comes along and Claude Code ignores it. A linked install beside a plugin or folder install loads every part twice, once under each name, and of a plugin and a folder install only one loads.

Checked on Claude Code 2.1.347 in a terminal on Linux. The desktop app was not tried: it runs its own copy of Claude Code, `/status` shows the version, and before 2.1.349 a forked checker can come back there without its text. The `disallowed-tools` field in a skill arrived in 2.1.152, so on an older version the checkers keep their tools. The eval suite needs 2.1.269 or later.

Git has to be installed. On Windows that is Git for Windows, which also brings the shell that the QA seat and the kit digest need. The desktop app loads no plugins in a WSL session.

## As a plugin

1. Add the marketplace: `/plugin marketplace add lov3g00d/grimoire`
2. Install the plugin: `/plugin install grimoire@grimoire`

Plugin parts are scoped by the plugin name: `grimoire:jarvis`, `/grimoire:brief`. An install stays on its version until you update it with `claude plugin update grimoire@grimoire` or in the plugin manager. A new session loads the new copy.

## As a folder

Clone or unpack the repository as `~/.claude/skills/grimoire`. Claude Code loads a folder there that holds a plugin manifest as a plugin, in every session and with no install step, so this route needs no terminal. Names carry the prefix. An update is a `git pull` or a fresh unpack.

## As symlinks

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

## Check a new install

1. `/status` shows the version of Claude Code the session runs.
2. Typing `/` lists the playbooks, with the prefix for a plugin or folder install.
3. `/challenge` on any plan or note, with its prefix where the install has one, comes back with findings in the fixed shape. That shows the forked checkers work.

In the default and accept-edits permission modes a session asks before it reads a playbook's reference files, because they sit in the toolkit's folder and not in the project. Say yes to that prompt, or add the toolkit's folder to the session. A run that nobody can answer, such as a headless one, needs the folder added.
