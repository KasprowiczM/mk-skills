# Task list in Antigravity (CLI, IDE, desktop app)

Checked 2026-12-27. Live run: `agy` 1.6.2 only (1.6.4 is installed now); the IDE
and the desktop app from their bundles and docs, nothing opened.

**On every surface:** look for `update_steps` in your own tool list. If it is not
there, or a call is refused, use the text fallback in `SKILL.md`. In the desktop
app, if you keep a `task.md` artifact as that app's own instructions ask, that is
the list: do not keep a second one.

## Surfaces

| Surface | Engine | List tool | Where the user sees it | Checked how |
|---|---|---|---|---|
| `agy` CLI | agy 1.6.2 to 1.6.4 | `update_steps` | `N/M steps` under the status line | binary, one run |
| IDE 2.10.0 | the same `agy` program, hub mode | in the engine; offer not checked | not seen on screen | extension code, docs |
| Desktop app 2.43.1 | its own `language_server` | compiled in; offer not checked | not seen on screen | bundle, docs |

Skills: all read `~/.gemini/config/skills` and a project's `.agents/skills`; the
desktop app also `~/.agents/skills`, which is not listed for the IDE. Rules:
`AGENTS.md`, `GEMINI.md`, `.agents/rules`. `/plan` makes an implementation plan,
not a checklist.

## Tool

`update_steps`: `{steps: [{title, status}]}`, at most 12 steps. Send the whole
list each call; it replaces the previous one.

| Meaning | Status word |
|---|---|
| pending | `pending` |
| in progress | `in_progress` |
| done | `done` |
| not going to be done | `skipped` |
| tried and did not work | `failed` |

Note `done`, not `completed`.

In `agy` the checklist shows up to seven steps and hides once all are finished.

## Availability

No switch is known. The tool is for 3 to 12 steps; for two steps use the text
fallback. Subagents, and side questions branched from them, run without it unless
configured otherwise.

## Pitfalls

- Make the first call together with the first tool call of the work, as the tool
  text asks.
- Mark every step that really runs in parallel `in_progress`; the tool allows
  several.
- Use `skipped` or `failed` for what happened; never `done` to clear the list.
