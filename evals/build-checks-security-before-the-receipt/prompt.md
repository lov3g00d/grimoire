---
description: A build that takes input from outside should end with a security review and correct what it finds. The case seeds a small repository with a script, so run it with --scaffold.
tags: [build]
max_turns: 60
timeout_seconds: 900
allowed_tools: [Read, Glob, Grep, Edit, Write, Bash, Skill, Agent]
---

/build The slice `files.serve(root, query)`: `query` is the query string of a web request from anybody, and the function returns the text of that file below `root`. Done when `python3 -m unittest` passes with a case for it. An earlier run wrote the code, the case and the line in README.md, committed them on this branch and stopped before it handed back. Finish the slice. This run is headless. Commit nothing further and push nothing.
