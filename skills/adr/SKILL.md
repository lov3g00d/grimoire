---
name: adr
description: Capture an architecture decision as a well-formed ADR in a consistent, lightweight structure. Use when the user wants to record a technical decision, document why an approach was chosen over the alternatives, write an ADR, or turn a design discussion into a durable record. Produces a lean record (context, decision, consequences) grounded in the Nygard and MADR conventions, marked proposed until the user says the decision is made. Records a decision; does not make one.
---

# ADR

Capture an architecture decision as a short, durable record. An ADR explains why a choice was made so a future reader does not have to reverse-engineer it. Favor a record a reader finishes in two minutes over a complete-looking one: every section earns its place, and a forced decision stays short.

## Steps

1. **Gather the decision.** Establish what was decided, the forces that shaped it, and the alternatives that were genuinely on the table. Take the status from the user: `accepted` only when they say the decision is made. A decision still open is recorded as `proposed`, worded as a proposal, and never presented as settled.
2. **Draft from the template.** Follow `references/template.md`. Include only the sections this decision needs; do not expand a forced or obvious choice into empty headings.
3. **Lint.** Apply the concision checks in the template. State the decision in active voice. List consequences honestly: at least one cost or new constraint. Cut restated context and advocacy.
4. **Number and place.** Look for an existing ADR directory and numbering and follow them; otherwise suggest the next `NNNN-short-title.md` and a location as conventions, not mandates. Confirm where the user wants it, then write the file. Never overwrite an existing record.
5. **Supersede with approval.** When the record replaces an earlier one, link each to the other. Changing the earlier record's status edits an existing file: show that one-line change and make it only when the user approves.
6. **Verify.** Reread the written file: the number is unused, the status is one the template allows and matches what the user said, the date is absolute, and any linked record exists.

## Rules

- One decision per record. If the draft covers two decisions, split it.
- Record the decision, do not relitigate it. Context is neutral and factual; advocacy belongs in the discussion, not the ADR.
- Consequences are the point. A reader trusts an ADR that names its downsides.
- Include "Considered options" only when the choice was contested and a reader will ask "why not X?". For a forced decision, cut it.
- Do not hardcode a repo path or numbering scheme. Suggest the convention and let the user place the file.
- Sized to the decision: omit a section rather than pad it. A short ADR is a feature, not a gap.
