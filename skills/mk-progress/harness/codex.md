# Task list in Codex (CLI, ChatGPT desktop app, IDE extension)

Checked 2026-12-27. Live runs: CLI 0.179.0 only (`codex exec`); the other
surfaces from bundles and docs, nothing opened.

**On every surface:** look for `update_plan` in your own tool list. If it is not
there, or a call is refused, use the text fallback in `SKILL.md`.

## Surfaces

| Surface | Engine | List tool | Where the user sees it | Checked how |
|---|---|---|---|---|
| CLI | codex 0.179.0 | `update_plan` | in the chat; status-line item `task-progress` | binary, live runs |
| ChatGPT desktop app (Codex) | bundled codex 0.180.0 alpha | `update_plan` in the binary | not seen on screen | bundle, docs |
| IDE extension | bundled codex 0.174.0 or 0.180.0 alpha | `update_plan` in the bundle | not seen on screen | bundle, docs |
| Plain ChatGPT chat | none known | not checked | none | not checked |

The app invokes a skill with `@`; the IDE extension with `$name` or `/skills`;
both can load it on their own. The IDE extension shares the CLI's config layers.
Whether the app shares them, and reads `~/.agents/skills`, was not checked.

## Tool

`update_plan`: `{explanation?, plan: [{step, status}]}`. Send the whole list
each call. At most one step can be `in_progress`.

Status words: `pending`, `in_progress`, `completed` (done). No skipped state:
drop a step that will not be done, and say why in `explanation`.

## Availability and setup

The tool is **off by default** in CLI 0.179.0. You cannot turn it on. The user
can, once, in `~/.codex/config.toml`, then start a new session:

```toml
[tools.update_plan]
enabled = true
```

Without the switch a CLI test run had no plan event and used the text fallback.
With it, `codex exec --json` shows the plan as a `todo_list` item whose `items`
are `{text, completed}`.

## Pitfalls

- The tool is refused in Plan mode. Write the steps as part of the plan text, and
  save them with the tool when the work starts.
- A second `in_progress` step is not allowed, even for parallel subagents: make
  the whole fan-out one step.
