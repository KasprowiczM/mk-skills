# Task list in Cursor / Grok Build

Cursor / Grok Build (desktop app, Agents Window, `cursor-agent` and `grok` CLI).
Checked 2026-12-27. Live runs: `cursor-agent` 2.0.25 only; the desktop app from
its bundle and docs, not opened.

**On every surface:** look for `TodoWrite` or `todo_write` in your own tool list.
Grok Build loads the schema on demand: call `search_tool` first, then
`todo_write`. That extra call is no reason to fall back to text. If neither tool
exists, or a call is refused, use the text fallback in `SKILL.md`.

## Surfaces

| Surface | Engine | List tool | Where the user sees it | Checked how |
|---|---|---|---|---|
| `cursor-agent`, `grok` CLI | agent host 2.0.25 | `todo_write` | chat and todos pane (`Ctrl+T`) | binary, `cursor-agent` runs, also with a rules-file line |
| Grok Build desktop 3.36.4 (was Cursor) | bundled agent host | `TodoWrite` or `todo_write`, by model | "To-dos" card, "N of M Done"; not seen on screen | bundle |
| Agents Window | a view inside the desktop app | as above | not seen on screen | bundle |
| Plan mode (desktop) | as above | not checked | editable plan with its own to-dos | not checked |

## Tool

Input: `{merge, todos: [{id, content, status}]}`. Seen in a CLI run with
`todo_write`; the desktop shape was not checked, so read the schema you have.

- `merge: true` updates items by `id`; unchanged fields can be left out. Keep the
  same `id` for the same step.
- `merge: false` replaces the list. Use it for a new or changed plan.

| Meaning | Status word |
|---|---|
| pending | `pending` |
| in progress | `in_progress` |
| done | `completed` |
| not going to be done | `cancelled` |

## Skills and rules

- Desktop: `~/.agents/skills`, `~/.cursor/skills`, a project's `.agents/skills`
  and `.cursor/skills`; `/` menu or automatic.
- Terminal UI docs list `~/.grok/skills`, `~/.agents/skills`, `./.grok/skills`.
  `~/.agents/skills` is the one user folder both read.
- Project-level skills load only in a trusted project (CLI).
- Rules: `.cursor/rules/*.mdc`, `AGENTS.md`, User Rules in the app settings.
  The CLI takes global rules from `~/.grok/rules/*.md`.

## Pitfalls

- With `merge: true` a dropped step stays in the list. Mark it `cancelled`, or
  send the new list with `merge: false`.
- The tool text asks for a list from three steps; make one for two as well. If
  the call is refused, use the text fallback.
- No switch is known. If the tool is missing in a mode, do not look for one.
