# Boss mode in Codex (CLI and Desktop)

Ladder checked 2026-12-22 with codex-cli 0.179.0 (`codex debug models`).

## Ladder

| Rung | Models (newest first) | `model` value | List price, USD per M tokens in/out | Notes |
|---|---|---|---|---|
| 1 | `gpt-6.3-astra`, `gpt-6.2-astra`, `gpt-6-astra` | `gpt-6.3-astra` | 8 / 40 | judgement |
| 2 | `gpt-6.2-sol`, `gpt-6.1-sol`, `gpt-6-sol` | `gpt-6.2-sol` | 2 / 10 | judgement |
| 3 | `gpt-6.1-terra` | `gpt-6.1-terra` | 1 / 5 | execution |
| 4 | `gpt-6-luna` | `gpt-6-luna` | 0.10 / 0.50 | **chores rung** |

| Boss | Delegate to | Consult |
|---|---|---|
| Astra | `gpt-6.2-sol` judgement, `gpt-6.1-terra` execution, `gpt-6-luna` mechanical and chores | nobody |
| Sol | `gpt-6.1-terra` execution, `gpt-6-luna` mechanical and chores | `gpt-6.3-astra` |
| Terra | `gpt-6-luna` mechanical, chores, small fully specified execution; the rest yourself | `gpt-6.2-sol`, then `gpt-6.3-astra` |
| Luna | nobody | `gpt-6.1-terra`, then `gpt-6.2-sol`, then `gpt-6.3-astra` |

Models on one rung never delegate to each other. `gpt-5.6-*` is not on the
ladder. Limit: 2 subagents at once by default; raise it only if your usage limit
allows it. Astra costs four times Sol and eight times Terra, so with an Astra
boss even middle-sized work is worth delegating.

## Delegate

`spawn_agent` with `task_name` (lowercase, digits, underscore), `message` (the
assignment), `model`, `reasoning_effort` and `fork_turns: "none"`.

- Always pass `fork_turns: "none"`: the default `"all"` copies the whole
  conversation into the subagent and ignores the model you chose.
- Always pass `reasoning_effort` with `model`; otherwise the subagent inherits
  the boss's effort, usually `high`.
- Corrections and follow-ups: `followup_task` (starts a turn). `send_message`
  only delivers text. `wait_agent` waits for updates, `interrupt_agent` stops
  one, `list_agents` lists them.

## Consult upward

Call `spawn_agent` with the next rung up, `reasoning_effort: "high"` and
`fork_turns: "none"`. Never `"all"` here: a full-history fork keeps the boss's
model and effort and takes no override, so you would be asking yourself.

- **Advisor**: the message carries the question with its context and "answer in a
  few hundred words, no tools".
- **Expert**: the message carries the goal, the files, "read-only" and "at most
  40 lines".
- Fallback without `spawn_agent`: `codex exec -m <id> -c
  model_reasoning_effort=high -s read-only --ephemeral "<question with all
  context>"`.

## Pitfalls

- Never give a subagent the effort `ultra` (it starts further subagents) or
  `persistent` (runs of many hours).
- "Do not edit files" is an instruction, not a sandbox: subagents inherit the
  boss's sandbox and approval settings.
- In non-interactive runs an action that needs a new approval fails and the
  error returns to the boss.
- Parallel writers on the same files collide: one set of files per writer.
- These tools are the `multi_agent` V1 path (deprecated, still on). With
  `multi_agent_v2` turned on, check the tool names first.
