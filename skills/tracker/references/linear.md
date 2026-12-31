# Linear

Reached through Linear's own connector. The names of its tools are in the list the connector gives you. When it asks for a sign-in, that is the user's to do.

| Action | How |
| :--- | :--- |
| `read` | The issue with its description, comments, parent, sub-issues and relations |
| `parts` | A sub-issue of the task for each part. When the plan came from no issue, one issue for the plan first, in the team the project names |
| `wait` | The relation "blocked by", on the part that has to wait |
| `status` | The states of that team, read from the connector. Their names differ between teams, so match by meaning and do not guess an id |
| `report` | A comment on the part, with the pull request |

What Linear does by itself, when its GitHub integration is on:

- A pull request is linked to an issue when the branch name or the title holds the issue's id, or when the description has a word such as `Fixes` before it. It then moves the issue, by default to In Progress when it opens and to Done when it is merged. Put the id of the part there, never `Fixes` with the id of the parent, and set no state by hand that the integration sets.
- A team can have Linear close the parent with its last sub-issue. That only counts the parts and checks nothing, so say so when the check of the whole is still to come.
- A sub-issue takes over team, priority and project from its parent.

A piece of a split part is a sub-issue of that part.

Sources: [GitHub integration](https://linear.app/docs/github), [parent and sub-issues](https://linear.app/docs/parent-and-sub-issues), [MCP server](https://linear.app/docs/mcp). Read in December 2026.
