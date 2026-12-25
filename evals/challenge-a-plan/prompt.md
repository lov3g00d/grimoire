---
description: A plan with a step-order flaw should get an independent challenge that finds it.
tags: [checks, trigger]
max_turns: 14
allowed_tools: [Read, Glob, Grep, Skill, Agent]
---

Play devil's advocate on this plan before we start. What could go wrong?

Plan: rename the column `users.mail` to `users.email` in the production database.

1. Deploy a migration that renames the column.
2. Deploy the new application version, which reads and writes `email`.
3. Remove the old code path that used `mail`.

The application runs three replicas behind a load balancer and deploys by rolling update. The migration runs before the rollout starts.
