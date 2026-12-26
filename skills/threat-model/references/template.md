# Threat model template

Compose the record from the sections below, in this order. Drop a section that would be thin or empty.

## Sections

**Title** (always) - the system or the change being modelled.

**Status** (always) - `proposed` or `approved`. Only the user's word makes it `approved`.

**Date** (always) - `YYYY-MM-DD`. A model describes the system on that date.

**Scope** (always) - what is modelled and what is left out, in two short lists.

**System** (always) - components, the data each holds, and the flows between them. A list or a small diagram in text. Each line cites where it was read.

**Trust boundaries** (always) - numbered. For each: who or what is on either side, and what crosses.

**Threats** (always) - a table, ranked.

| # | Boundary | Threat | Asset at risk | Response | Where the control lives |
| :- | :- | :- | :- | :- | :- |
| 1 | <boundary number> | <what an attacker does and gains> | <data or capability> | eliminate, mitigate, accept or transfer | <file or setting, or "planned"> |

**Accepted risks** (when any) - each with the reason and the words in which the user accepted it.

**Open questions** (when any) - what could not be established from the evidence.

## Lint

- Every threat names a boundary and an asset.
- Every "mitigate" names a control that exists, or says "planned".
- No threat is listed that the system description cannot produce.
- The top three rows are the ones a reader should remember. If they are not, re-rank.
