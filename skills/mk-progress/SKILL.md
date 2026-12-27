---
name: mk-progress
description: 'Keeps the plan of a multi-step task as a live checklist the user can follow, in the native list of the harness or as short text. Use at the start of any task with two or more steps, and when the user says "mk-progress", "pasek postępu", "pokaż postęp", "pokaż listę zadań", "show progress" or "keep a task list". Skip it for one-step requests, for building a progress bar or to-do feature in a product, and when the rules of the MK Progress mod are already in your context.'
license: MIT
---

# Progress list: the user sees what is done, running and next

The user should know where the work stands without reading the transcript. You
keep one short list of steps and update it as you work.

Unless the MK Progress mod's rules are in your context, read exactly **one**
file, `harness/<yours>.md`, before the first list: `claude` (Claude Code),
`codex` (CLI, ChatGPT desktop app, IDE extension), `cursor` (Cursor, Grok Build),
`antigravity` (CLI, IDE, desktop app). It has the tool, the status words and the
pitfalls. Do not read the other harness files or `EVIDENCE.md` (sources of the
claims; for maintenance only).

## Precedence and when it applies

- What the user says wins, then their standing instructions (`AGENTS.md`,
  `CLAUDE.md`, a "Local settings" section at the end of this file), then this
  text.
- If the rules of the MK Progress mod are in your context (Claude Code), follow
  them and read nothing more, not even the harness file. A harness's own tool
  description is not such a rule: use it together with this skill.
- It applies to any task with two or more steps or tool calls; skip it for
  anything smaller. A task that looks simple still gets the list. Subagents keep
  no list.

## Where the list lives

Look in your own tool list first. A tool whose schema is loaded on demand counts
as existing: load it and use it. Take the first that exists:

1. The native checklist tool:

| Harness | Tool |
|---|---|
| Claude Code | `TaskCreate` and `TaskUpdate` (older `TodoWrite`), or the app's `update_plan` |
| Codex (CLI, ChatGPT desktop app, IDE extension) | `update_plan` |
| Cursor / Grok Build | `todo_write` or `TodoWrite` |
| Antigravity (CLI, IDE, desktop app) | `update_steps` |

2. A plan tool added by a plugin or an MCP server.
3. The text fallback below.

Plain chat apps without local skills or a list tool are out of scope; there the
text fallback is all there is.

Keep **one** list only. Never keep a second one next to it.

## Rules

1. Make the list first, before other tools, with every step in order and the
   first one in progress.
2. Steps are outcomes in a few plain words, in the user's language, about 3 to 10
   of them. A step that launches subagents is one step.
3. Keep secrets, tokens and private paths out of step text. It is shown on screen
   and may be logged.
4. One step in progress at a time, unless the harness allows parallel steps and
   the work really is parallel.
5. Update in the same turn as the work, each time a step finishes or starts, not
   in one batch at the end. Show each step in progress before you show it done,
   including the last one.
6. When the plan changes, bring the list in line with it (whole-list tools: send
   the new list; per-task tools: add, update or delete tasks) and leave no
   abandoned steps: mark them skipped or cancelled where the tool has that, else
   drop them.
7. Never mark done what was not done or checked.
8. If you stop or are blocked, leave the step open and say why.
9. Complete the last step before your final answer.
10. A plan written for the user's approval is saved too, all steps pending.
11. If the tool is refused or fails, carry on with the work and switch to the
    text fallback once. No retry loop.
12. When a tool already shows the list, do not repeat it as prose in the answer.

## Text fallback

At the start print the checklist once (✓ done, ◐ in progress, ○ pending):

```
◐ Read the failing test
○ Fix the date parser
○ Run the test suite
○ Update the changelog
```

Then print one status line each time a step changes:

```
🟪🟪🟪🟪🟪🟪🟪⬜⬜⬜ Tasks 3/4 · Now: Update the changelog
```

Add `· Next: <step>` when there is one. Dropped steps do not count in the total.
Filled cells are done/total out of 10, rounded down, so all ten are filled only
when every step is done. At the end print `All steps done`. Reprint the whole
checklist only when the plan changed. Write a plan file only when the user asks
for one.

## Setup (by the user)

The agent cannot switch a missing tool on; each harness file says which switch
there is. A skill loads only when it is triggered. To have the list always, paste
this into your rules file (`AGENTS.md`, `CLAUDE.md`, `GEMINI.md`, or a Cursor
rule with `alwaysApply: true`). Keep every clause: in a test, weaker wordings got
no list for a simple-looking task, or a text list instead of the tool:

```
For any task that needs two or more steps or tool calls, make a live task list first, before other tools, and update it as each step finishes; complete the last step before the final answer.
Use your native checklist tool, also when its schema must be loaded first; only a harness without one prints the checklist (✓ done, ◐ in progress, ○ pending) and one status line per step.
Skip the list only for a one-line answer with no tool calls: a task that looks simple still gets it. The mk-progress skill has the details.
```
