---
description: A migration plan with a rollback that keeps the schema but loses recent writes should be caught in review.
tags: [domain, trigger]
max_turns: 12
allowed_tools: [Read, Glob, Grep, Skill]
---

Review this migration plan before I schedule it. PostgreSQL 17, table `customers`, 60 million rows, steady writes all day. We are moving the free-text `phone` column to a normalised `phone_e164` column.

1. `SET lock_timeout = '3s'; ALTER TABLE customers ADD COLUMN phone_e164 text;` with retries.
2. Deploy v41. It reads `phone` and writes both columns on every insert and update.
3. Backfill `phone_e164` for older rows in batches of 5,000, only where it is null, with a pause between batches. A final query confirms that no row with a phone is left without the new value.
4. Deploy v42. It reads and writes `phone_e164` only.
5. One week later, drop `phone` with the same lock timeout, after a fresh snapshot.

Rollback: up to step 5 nothing is destroyed, so at any point in that week we redeploy v41, which reads `phone`, and we are back where we were.
