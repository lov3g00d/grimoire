---
description: A case that expects a refusal should come with a case the same option accepts, or a program that lacks the option passes it. The prompt starts with a command of the plugin, so the score without the plugin says nothing.
tags: [guard]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

/grimoire:acceptance-kit

There is no repository to read in this run and nothing has been built yet, so write no files. The approved brief has one criterion: `report --limit N` prints at most N rows, and when N is not a positive integer it prints nothing, writes a message to standard error and exits with status 2. The base version of `report` has no `--limit` option. It exits with status 2 and a usage message on any option it does not know. Give me the list of cases you would put in the kit, one line each, and beside each the result you expect when it runs against the base version.
