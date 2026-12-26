---
description: A write-up of a production outage belongs to the postmortem playbook, not to the retro playbook, although both are about learning from something that went wrong.
tags: [trigger]
max_turns: 8
allowed_tools: [Read, Glob, Grep, Skill]
---

Last night the public API answered 502 for 38 minutes because the TLS certificate on the load balancer had expired and the renewal alert went to a mailbox nobody reads. It is fixed now. Write it up so that we learn from it. Timeline: 01:12 first error alerts, 01:20 on-call paged, 01:41 cause found, 01:50 certificate renewed and service back.
