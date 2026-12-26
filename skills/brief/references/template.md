# Brief template

Compose the brief from the sections below, in this order. Drop a section that would be thin or empty.

## Sections

**Title** (always) - a short noun phrase that names the outcome, not the problem.

**Status** (always) - `draft` or `approved`. Only the user's word makes it `approved`.

**Date** (always) - `YYYY-MM-DD`.

**Goal** (always, one or two sentences) - the outcome and who or what it is for.

**Context** (when it is not obvious) - the facts a builder needs and cannot see in the code: a link to the issue, the decision record, the incident. Links, not copies. A lesson from a shared knowledge base that shaped a failure mode is named here by its title, marked `unreviewed` when nobody had reviewed the entry.

**In scope / Out of scope** (always) - two short lists. Name the paths or components a change may touch. Name what stays untouched even though it is nearby.

**Acceptance criteria** (always) - numbered. Each one is a behaviour and how to observe it.

**Constraints** (when they exist) - compatibility to keep, interfaces that must not change, limits on time or cost, approvals already given, quoted.

**Failure modes** (always for anything larger than a small fix) - how this could go wrong after it ships, and what would reveal each.

**Slices** (when the work is split) - an ordered list. Each slice has a name, the criteria it covers, and its own check.

**Open questions** (when they exist) - what is undecided and who decides. A brief with open questions stays `draft`.

## Lint

- A criterion that two people could judge differently is rewritten or split.
- Every criterion is covered by exactly one slice.
- No section restates another.
- Nothing in the brief tells the builder how to implement, unless the how is itself a constraint.

## Example

    # Reject uploads over the size limit before reading them
    Status: approved
    Date: 2026-03-04

    ## Goal
    The upload endpoint refuses a file over the configured limit without
    buffering it, so one large request cannot exhaust the worker's memory.

    ## In scope
    - `server/upload/` and its tests
    ## Out of scope
    - The limit's default value
    - The client's progress bar

    ## Acceptance criteria
    1. A request whose Content-Length exceeds the limit gets status 413 and
       the body is not read: the handler's bytes-read counter stays at 0.
    2. A chunked request with no Content-Length is cut off once the limit
       is passed, with status 413.
    3. A request at exactly the limit succeeds as before.

    ## Failure modes
    - The check trusts Content-Length and a client lies. Revealed by
      criterion 2.
    - The limit is read once at start and a config reload is ignored.
      Revealed by a test that changes the limit between two requests.
