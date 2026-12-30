---
name: herdr-agent-relay
description: Prompt, open or resume a coding agent session in Herdr.
---

# Herdr agent relay

## When to use

The user asks you to pass a prompt to a coding agent, open an interactive agent session, or resume an earlier agent conversation. Herdr is the terminal workspace manager those sessions live in. Use it, not tmux.

## Agents

| Agent | Herdr kind | Continue the latest | Resume by ID | Fork | Deeper reasoning for one turn |
|---|---|---|---|---|---|
| Claude Code | `claude` | `--continue` | `--resume <id>` | add `--fork-session` | the word `ultrathink` in the prompt |
| Codex | `codex` | `resume --last` | `resume <id>` | `fork <id>` or `fork --last` | none: ask in plain words |
| pi | `pi` | `--continue` | `--session <id>` | `--fork <id>` | none: ask in plain words |
| Antigravity | `agy` | `--continue` | `--conversation <id>` | none | none: ask in plain words |

These are the arguments of each agent's own command. "Latest" means the most recent conversation for the directory the agent starts in. Check `<command> --help` before relying on a flag after an upgrade.

A one-turn keyword goes into the prompt as a bare word, outside quotes, brackets, paths and commands, next to the request in plain words. The plain request stands on its own if the keyword is not recognised: do not send the prompt again. Some agents also act on a keyword that starts a multi-agent workflow. Never write such a word in a prompt, quoted or in passing, unless the user asked for that run.

## Resolve the session

Herdr runs one server per named session, and the user keeps one per client or area of work. Your terminal does not carry your pane's environment, so an unqualified `herdr` command reaches the `default` session whichever one you are in. Resolve the session first, then name it on every `herdr` command for the task as `herdr --session <session>`, reads and prompts included. Only `herdr session list` takes no session.

Take the first rule that applies:

1. A session the user names is the only one to use, once `herdr session list --json` shows it running.
2. A session the user has already tied to this repository, in this conversation or in that repository's project instructions.
3. The one running session that has an agent in the repository. Take the sessions from `herdr session list --json` and list the agents of each running one with `herdr --session <session> agent list`. Your own pane, a `hermes` agent whose `cwd` is your working directory, counts when it matches the target, even with no builder there yet. Never infer a session from its name or path, and never start a stopped one.
4. For a repository of the user's own that is open in none of them, the session your own pane is in. It is theirs when the owner in its `origin` is the login that `gh api user --jq .login` prints.
5. In every other case, such as a match in several sessions or a repository of somebody else that is open in none, the scope is unresolved. Ask which session, and start nothing until answered.

- An agent matches when its `cwd` and the target resolve to the same `git -C <path> rev-parse --show-toplevel` or, outside a repository, are the same directory. A parent folder or a sibling checkout does not match. "Repository" below means that root or that directory.
- A failed `herdr` command, a named or tied session that is not running, or a repository root you cannot verify means discovery is unavailable. That is not a confirmed absence of agents and not grounds for a headless run: report it and ask.

## Find the agent

- List the agents of the resolved session with `herdr --session <session> agent list`. Each entry has its kind in `agent`, its state in `agent_status` and its directory in `cwd`. Targets are a pane ID such as `w1:p1` or a unique agent name. Parse IDs from the JSON, never from examples or sidebar order.
- Route only to a project or named agent the request identifies. A repository name is enough when exactly one agent of the requested kind matches that checkout. When the request names no kind and one agent of any kind matches, use it. With several candidates, ask which one. Never route by the focused or last-used pane, and never to your own pane.
- Confirm the target with `herdr --session <session> agent get <target>`: the agent kind, its working directory and its status. What its conversation is about shows in `terminal_title_stripped` and in the visible pane.

## Prompt a running agent

1. Read the pane first: `herdr --session <session> agent read <target> --source visible`. Send only when the status is `idle` or `done`, the repository matches, and the composer is visible and empty or holds only a suggestion (see below). An idle agent can still hold a draft in its composer. If the agent is `working`, `blocked` or `unknown`, a draft is present, or the composer is not clearly visible, leave the pane alone and ask the user.

   Text in the composer is not always a draft. Claude Code shows a suggested next prompt there as dimmed placeholder text, which disappears when anything is typed. When the composer is not empty, read it again with the styling made visible, because your terminal tool strips raw escape codes:

   ```
   herdr --session <session> agent read <target> --source visible --format ansi | cat -v | tail -n 6
   ```

   On the composer line, text that follows `^[[2m` (the dim attribute) is a suggestion and does not block you; text without it is the user's draft. Never submit a suggestion as if the user had written it.
2. Submit with a Herdr timeout in milliseconds that ends before the terminal call's own. The terminal tool runs a call in the foreground for at most 600 seconds, so set that and give Herdr less:

   ```
   herdr --session <session> agent prompt <target> "<text>" --wait --timeout 570000
   ```

   Without `--timeout` the wait has no end once the agent starts working. For an inspection request, tell the agent in the prompt to change nothing. Pass the text as one quoted argument, never through a heredoc or a command substitution: the deny rules read a heredoc body as commands.
3. Read the reply as plain text and separate the agent's answer from the composer:

   ```
   herdr --session <session> agent read <target> --source recent-unwrapped --lines <N>
   ```

   If a larger read still does not show the whole reply, ask the agent to write it as Markdown in a temporary directory and answer with the path, then read that file. This is a fallback, not the first request.
4. On `timeout`, `agent_prompt_stalled` or any unclear result, inspect with `agent get` and `agent read` before doing anything else. The prompt may have been delivered, and sending it again duplicates the work. Until a read shows it did not arrive, do not send it again: not to this pane, not to another agent, not headless. If the agent is still `working`, the prompt arrived: wait again with `herdr --session <session> agent wait <target> --timeout 570000`.
5. `agent_blocked` means a permission or question dialog is waiting. It is the user's to answer.
6. Before relaying claims about a repository's state, confirm the staged, unstaged and untracked facts with read-only Git in that checkout.

## Open a new session

When the user asks for one, or when the session is resolved and no agent of the requested kind is in the repository, or the job is a read-only question and the only one there is busy or in a conversation about something else. Say which pane you opened.

1. Pick the workspace: the one the user names, otherwise the one an agent in that repository already uses, your own pane included. Create a tab there without taking focus:

   ```
   herdr --session <session> tab create --workspace <workspace_id> --cwd <repository> --label <name> --no-focus
   ```

   The tab's `<name>` is the one the agent starts with in step 2, and it states the job, not the tool.

   With neither, the project gets its own workspace, labelled with the repository's name. Reuse one with that label from `herdr --session <session> workspace list`, or create it:

   ```
   herdr --session <session> workspace create --cwd <repository> --label <name> --no-focus
   ```

   Either command returns the pane ID in `.result.root_pane.pane_id`.

2. Start the agent in that pane. The command returns once the agent is ready for input, and the agent's own arguments go after `--`. `<name>` is lowercase letters, digits, `-` or `_`, starts with a letter, is at most 32 characters and is unique among live agents. `agent_not_ready` means a startup dialog is waiting, and it is the user's to answer:

   ```
   herdr --session <session> agent start <name> --kind <kind> --pane <pane_id> -- <agent-args>
   ```

   If the start reports `agent_pane_busy` on a pane you just created, its shell is still starting. Read it with `herdr --session <session> pane read <pane_id>`, and once an idle prompt shows, retry the same start once in that pane. Do not create a second tab and do not type into a running program.
3. To carry an earlier conversation forward, pass the arguments from the table. Fork when the source conversation must stay as it is; Antigravity has no fork, so say that continuing will add to the original. A fork copies the conversation, not the repository.

## Close what you opened

A pane you opened for a job is closed in the turn in which you report the job's result. A pane the user asked for to work in stays.

1. Leave it open while the agent is not `idle` or `done`, its last reply asks something, a correction is still to come, something it started is still running, or the composer holds a draft. A suggestion is not a draft, see above. When a pane stays open, say which one and what it waits for.
2. Save what exists only in the pane. A finding, a review or a record that a later step needs goes to the card or the notes of the job first. Read the conversation's ID, which is `.result.agent.agent_session.value` in:

   ```
   herdr --session <session> agent get <target>
   ```
3. Close the tab by the ID its creation returned in `.result.tab.tab_id`:

   ```
   herdr --session <session> tab close <tab_id>
   ```

   When the tab holds another pane, close only yours, with `herdr --session <session> pane close <pane_id>`.

Every report about a closed pane ends with the line `Closed: <name>, resume with <id> in <directory>`, in the chat and on the card when there is one. Without it nobody finds the conversation again. When there is more to do later, open a new session in that directory with the arguments that resume the ID. A result that waits for the user's decision does not keep a pane open.

## Never

- Clear a draft or answer a permission prompt on the user's behalf.
- Stop a Herdr server, or close a pane, tab or workspace you did not create.
