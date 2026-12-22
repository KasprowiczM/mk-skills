# Boss mode in Antigravity (IDE and `agy` CLI)

Ladder checked 2026-12-22 with agy 1.6.2. The IDE is untested.

**First step:** run `agy models` once. The list depends on the signed-in Google
account, and a rung that is not listed does not exist for this session. If your
own model has nothing listed below it, say so once and work alone. Do not log in,
log out or switch accounts for this.

## Ladder

| Rung | Models | List price, USD per M tokens in/out | Notes |
|---|---|---|---|
| 1 | `gemini-4-carbon-*` | 4 / 20 | judgement |
| 2 | `gemini-4-neon-*` | 3 / 15 | judgement |
| 3 | `gemini-helium-*`, `gemini-4-hydrogen-*` | 1.50 / 7.50 | **chores rung** and execution; one rung, prefer Helium to start on |

| Boss | Delegate to | Consult |
|---|---|---|
| Carbon | `mk-boss-flash`: execution, mechanical, chores; judgement yourself | nobody |
| Neon | `mk-boss-flash`: the same | `gemini-4-carbon-high` |
| Helium, Hydrogen | nobody | `gemini-4-neon-high`, then `gemini-4-carbon-high` |
| Claude model served here | `mk-boss-flash` only | Sonnet: `claude-opus-5-5-high`; Opus: nobody |

Limit: 5 helpers at once. The bottom rung is not a tenth of the price here but
about a third to a half, so delegate whole pieces of work (section 2 of the
skill), not single steps.

## Delegate

`invoke_subagent` with the role `mk-boss-flash` and the assignment as the prompt.

- The model comes from the agent definition (`model: flash`), not from the call.
  A helper without a definition runs on the boss's model and saves nothing.
- The definition is `helpers/antigravity/mk-boss-flash.md`; Antigravity reads it
  from `~/.gemini/config/agents/` (`install.sh` puts it there). `agy agents` does
  not list it, so check that the file exists. If it is missing, create the same
  definition with `define_subagent` for this session and tell the user.
- In tests `flash` ran as Hydrogen at high effort. A helper's effort cannot be
  set.
- Corrections and follow-ups: `send_message` to the subagent's ID. A killed
  subagent cannot be woken.

## Consult upward

No helper is above the boss. Ask in a separate one-shot process, with an ID that
`agy models` lists:

```bash
agy --model gemini-4-neon-high --mode plan --output-format json -p="<question>"
```

- Attach the prompt with `=`; in `-p --model ...` the flag takes `--model` as the
  prompt.
- Advisor questions begin with: "This is a question, not a task: answer in text
  only, use no tools, create no plan and no files." Without it Neon wrote an
  implementation plan. An Expert may read files, is read-only, writes no plan and
  reports in at most 40 lines.
- The process has no conversation, so the question carries the context.
- `mk-boss-pro` (`model: pro`) is **not** above the boss: `pro` ran as Helium at
  xhigh effort. It is a cheaper read-only second opinion for a Neon or Carbon
  boss.

## Pitfalls

- Helpers use the same quota as the boss. One that runs out ends with `Error:` in
  `/agents`, not with a report. `/swarm` is quota-heavy; do not use it here.
- A definition without `tools` gets only a small read-only set and can neither
  edit nor run commands. The helpers therefore list their tools; a misspelled
  name in that list can hang the subagent.
- In headless runs start the boss with `--mode auto`, or the helper's commands
  may be refused.
- Helpers inherit the boss's permissions; in headless `-p` runs their questions
  are skipped.
- The built-in "Orchestrator" models pair a planner with their own executor. In
  such a session that replaces this skill's delegation.
