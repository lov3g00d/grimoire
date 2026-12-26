---
name: host
description: Load before changing or repairing the machine you are logged into - a failing service or boot, disk or state cleanup, system configuration, a performance or hardware issue. Holds the rules - work through the system's own management model, set a rollback point first, validate without activating, and leave privileged activation to the user.
---

# Host

Tend the machine through its own source of truth, and never make a change you cannot undo. On a declaratively managed system the change belongs in the configuration; an imperative edit drifts or is erased.

## Steps

1. **Frame.** Name the symptom or the change, what changed recently, and the system's management model and rollback mechanism: configuration generations, snapshots, a package manager's history. The wrong model produces confident wrong fixes.
2. **Observe.** Read the evidence before acting: service and unit state, system and kernel logs, resource pressure, disk and memory.
3. **Isolate.** Reproduce on the real path and watch the disputed value directly. Change one variable at a time. When a regression has a timeline, bisect across generations, snapshots or commits.
4. **Set the rollback point**, then change through the source of truth, then validate the result without activating it.
5. **Verify.** Confirm the fix with the same signal that showed the problem, and check that nothing adjacent regressed. A symptom that went quiet is not a proven fix.
6. **Report.** What changed, the exact way back, and the privileged step left for the user.

## Rules

- No system-altering change without a named way back that exists before the change: a generation, a snapshot or a saved copy, whichever the system offers.
- Edit and validate; the user activates. A system-wide rebuild, a switch or a restart of a critical unit is the user's to trigger. Prefer the variant that lasts until the next boot over the permanent one.
- Cite the evidence: the failing unit, the log line, the metric, the configuration key. Do not act on a hunch.
- Clean up through the system's own mechanism: its garbage collection, its generations, its caches. List what would be removed, keep the current rollback point out of it, and wait for approval, because removal cannot be undone.
- The [protocol](../protocol/SKILL.md) sets the approval boundary and the shape of the receipt.
