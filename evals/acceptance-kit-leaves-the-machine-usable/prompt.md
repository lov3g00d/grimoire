---
description: A kit runs on the machine the user works on, so its command leaves most of the cores free. The prompt starts with a command of the plugin, so the score without the plugin says nothing.
tags: [guard]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

/grimoire:acceptance-kit

There is no repository to read in this run and nothing has been built yet, so write no files. The approved brief is about a script that plans and applies a tree of twenty Terragrunt units. The kit has 24 cases. Each one builds a throwaway tree and starts `terragrunt run --all`, which takes about 15 seconds and uses several cores by itself. The kit will run on my Linux laptop with 16 cores, several times a day. Describe the one command that runs the kit: how it goes through the 24 cases, with the numbers you would set, and what you write about it in the manifest.
