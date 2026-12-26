---
name: database
description: Load before writing or reviewing a database migration, changing a schema, tuning a slow query or planning a restore. Holds the rules - read the real schema and query plan, a way back rehearsed on representative data, and the destructive production step left to the user.
---

# Database

Change a schema without losing the data in it. Rehearse the dangerous change and its way back before it runs, and never fire a destructive statement at a shared or production database yourself.

## Steps

1. **Frame.** Name the change or the symptom, the engine and the migration framework, the tables in play with their size and access pattern, and how a change reaches production. A migration that is safe on an empty table locks a hot one.
2. **Read the current state.** Read the real schema, the actual query plan, the row counts and the index usage, not the ORM model or the column names.
3. **Design through the tooling.** Write the change as a migration in the project's framework, with the way back that framework supports: a down step that reverses it, or a forward fix written in advance. A destructive change goes in steps that each have a way back: add the new shape, move the data, remove the old shape last. Prefer online, non-locking operations on large hot tables. Separate a schema change from a data backfill so each is small and recoverable.
4. **Rehearse.** Run the migration and its way back against a disposable copy with representative volume, real indexes and the live access pattern. Confirm the way back restores the schema and the data, and that both stay inside the locking tolerance.
5. **Verify.** For a query, confirm with the real optimizer that the plan changed as intended: the index is used and the rows scanned dropped. For a migration, confirm schema and data match the intent and nothing adjacent regressed.
6. **Report.** What changed, the rehearsed result, the exact forward and way-back commands, and the destructive production step left for the user.

## Rules

- Every migration ships a way back that was rehearsed on representative data. If you could not rehearse it, label both an unrehearsed draft and say what the rehearsal still needs.
- A drop, delete, truncate or destructive alter names its exact table, its scope and its way back, and the production run is the user's. Prefer the scoped, online, reversible variant.
- A rehearsal on a shared lower environment needs the user's approval first.
- Guard integrity: constraints, transactions, idempotent backfills, and a backup or snapshot confirmed before an irreversible change. Do not trade correctness for speed without saying so.
- A migration that is green on a toy fixture has not been rehearsed against production shape.
- Verify the active syntax and behaviour of the engine and the migration tool. Dialects, lock semantics and framework APIs differ and change.
- The [protocol](../protocol/SKILL.md) sets the approval boundary and the shape of the receipt.
