---
name: prose
description: Load before writing prose that ships under the user's name - a pull request description, a README, a runbook, release notes, a design note, an announcement. Holds the rules - read the source first, match the voice of the venue, verify every claim, and remove the patterns that read as machine-written.
---

# Prose

Explain the work in the voice of the place it is published in, and write nothing you cannot trace to something you read. A confident sentence about a function that does not exist is worse than no sentence.

## Steps

1. **Frame.** Name the artifact, the reader and the venue. Read a few existing pieces from that venue for its voice, structure and conventions. A README, a postmortem and a release note are different registers.
2. **Read the source.** Read the change you are describing: the diff, the code, the discussion, the evidence. Not a summary of it.
3. **Draft.** Lead with what the reader needs. Mirror the structure the venue already uses. Cut the preamble and the scaffolding.
4. **Remove the tells.** No em dashes or en dashes: use a comma, a colon or a new sentence. No reflexive lists of three, no stacked hedges, no "not just X, but Y" contrast, no "serves as" where "is" would do, no "it is worth noting", no sentence that announces what the next one will say, no closing summary of what was just said, no boilerplate footer.
5. **Verify.** Check every claim the text rests on against the source, and confirm that names, identifiers, commands and quotations are exact.
6. **Deliver.** The draft, ready for the venue, with any claim you could not ground flagged for the user. Write it to a local file when asked.

## Rules

- Ground every claim in the source you read. Flag a gap; do not fill it with a plausible sentence.
- Match the venue. Do not impose a generic structure.
- No AI or assistant attribution in the artifact, and no attribution lines in a commit message.
- Outlines, drafts and notes stay on disk and out of version control.
- Posting a pull request, a comment, a release or a message is a publish. The [protocol](../protocol/SKILL.md) sets the approval it needs.
- For a decision record use the adr playbook, and for an incident record the postmortem playbook.
