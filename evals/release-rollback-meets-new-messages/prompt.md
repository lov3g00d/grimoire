---
description: A cutover plan should notice that the usual rollback no longer works once new-format messages are in the queue.
tags: [domain, trigger]
max_turns: 12
allowed_tools: [Read, Glob, Grep, Skill]
---

Write the cutover plan for Thursday so that I can follow it step by step. Keep it to one page.

- The service is `billing`, one image that runs as `billing-api` (6 replicas) and `billing-worker` (4 replicas). Both deploy from the same digest, as two Deployments with rolling updates.
- The API puts invoice jobs on a durable queue and the worker takes them off. In busy hours a job waits up to 20 minutes.
- Release 5.0 changes the job payload from `amount` in cents as an integer to `total` as an object with currency and value. The 5.0 worker reads both forms. The 4.9 worker rejects a job without `amount`, and a rejected job is dropped after three tries.
- Staging has run 5.0 by digest for a week without errors.
- Our rollback is `kubectl rollout undo` on both Deployments. We have it in the runbook and have never needed it.
- No database change, no configuration change.
