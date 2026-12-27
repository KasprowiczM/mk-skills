# Task list in Claude Code (CLI and desktop Code tab)

Checked 2026-12-27 with Claude Code 2.1.355 (docs and binary).

**With the MK Progress mod** its rules are already in the system prompt and win.
Follow them and ignore the rest of this file. The mod draws the bar from the
native list or from its own `plan` tool.

## Tool

Take what is in your tool list, including deferred tools (load the schema first).

| Tool | Input | Status words |
|---|---|---|
| `TaskCreate`, `TaskUpdate` | one task per call (`subject`, `description`; read the schema); update by id with `status` | `pending`, `in_progress`, `completed` (`deleted` removes a task) |
| `TodoWrite` (older) | the whole list, `todos` | `pending`, `in_progress`, `completed` |
| `mcp__ccd_turn__update_plan` (desktop Code tab) | the whole list, or `advance` / `done` / `start` by step number | read its schema |
| `mcp__mk-progress__plan` (only with the mod) | `{title?, steps: [{text, status}]}`, the whole list each call | `pending`, `in_progress`, `completed` |

**Where the user sees it:** the task list of the terminal or the app; with the
mod, also a bar above the prompt.

## Availability and setup

- By default the Task tools and `TodoWrite` come only with Opus 4.7, Sonnet 4.6,
  Haiku 4.5 and earlier models. On newer models they are left out
  (background and cloud sessions have them on every model).
- To get them, set `CLAUDE_CODE_ENABLE_TODO_TOOLS=1` before starting Claude Code
  (or in `env` in `settings.json`).
- `TodoWrite` replaces the Task tools only with `CLAUDE_CODE_ENABLE_TASKS=0`.
- Or install the MK Progress mod, which brings its own `plan` tool.

## Pitfalls

- With the Task tools, one change is one call. Set the next step `in_progress`
  when you complete the last one.
- Do not keep the mod's `plan` tool next to a native list.

**No tool:** use the text fallback in `SKILL.md`.
