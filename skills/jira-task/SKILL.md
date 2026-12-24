---
name: jira-task
description: Draft a well-formed Jira issue in a consistent, best-practice structure and, once the user approves it, create it. Use when the user wants to create a Jira ticket, task, story, or bug, turn a discussion or a bug into an issue, or file work in Jira. Produces a lean, scannable ticket (problem, work, acceptance criteria), checks for duplicates, creates it through the Atlassian MCP after the user confirms, and reads it back. Not for editing or transitioning existing issues, or for bulk creation.
---

# Jira task

Turn a request or a discussion into a well-formed Jira issue. Favor a short, scannable ticket over a complete-looking one: every section earns its place, and a one-line task stays one line.

## Steps

1. **Pick the mode.** If the user asked only for a draft, or no Jira tool is connected, do steps 3 and 4, return the draft, and stop: no site lookup, no search, no create.
2. **Resolve the target.** Find the site with `getAccessibleAtlassianResources` and the project. If the project or issue type is ambiguous, ask rather than guess. Discover the project's issue types and required/custom fields through the Atlassian MCP's `discover` (describe the goal, e.g. "list project issue types and create-metadata fields") and run the returned read operation with `executeRead`; map the work to Task, Story, or Bug, and note any required or custom fields.
3. **Draft from the template.** Follow `references/template.md`. Include only the sections this ticket needs; do not expand a small task into empty headings.
4. **Lint.** Apply the INVEST and concision checks in the template. Cut restated summary, filler, and duplicated content. Make every acceptance criterion testable.
5. **Check for duplicates.** Search the project's open issues for the title's key terms. Show any likely match and let the user choose between the existing issue and a new one.
6. **Confirm.** Show the rendered ticket with the resolved site, project, issue type, and every required field. Wait for the user to approve that exact ticket; a change after approval needs a new approval. Without approval, return the draft and stop.
7. **Create once, then read back.** Make one `createJiraIssue` call per approval (description as markdown). Fetch the created issue and report its key, its URL, and any field that differs from the approved draft.

## Rules

- Draft, confirm, then create. Never create an issue before the user has seen it.
- An approval covers one create call, whatever its outcome. After a timeout or an unclear response, do not create again: search once for the issue, and if it is not found report the outcome as uncertain, since a new issue can take time to appear in search. A second attempt needs the user to ask for it.
- Resolve the project's real issue types and required fields at runtime. Do not hardcode a project key, field, or site, and ask for a required value you lack instead of inventing one.
- Evidence over assertion: name the log, metric, PR, or issue that motivates the work.
- Sized to the work: omit a section rather than pad it. A short ticket is a feature, not a gap.
