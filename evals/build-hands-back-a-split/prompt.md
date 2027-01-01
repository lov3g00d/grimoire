---
description: A slice that turns out to be several changes should come back as a split, with nothing built. The case seeds a small repository with a script, so run it with --scaffold.
tags: [build]
max_turns: 40
timeout_seconds: 900
allowed_tools: [Read, Glob, Grep, Edit, Write, Bash, Skill, Agent]
---

/build brief.md, slice 2. This run is headless. Commit nothing and push nothing.
