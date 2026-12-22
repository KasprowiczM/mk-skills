# Boss mode in Claude Code (CLI and desktop Code tab)

Ladder checked 2026-12-22 with Claude Code 2.1.355. Tool parameters change: if
a call fails, read the error and the current tool schema.

## Ladder

| Rung | Models | `model` value | List price, USD per M tokens in/out | Notes |
|---|---|---|---|---|
| 1 | Fable 5.2 | `fable` | 8 / 40 | judgement; **consent** before an upward call (can bill usage credits) |
| 2 | Opus 5.6, 5.5 | `opus` | 4 / 20 | judgement |
| 3 | Sonnet 5.6, 5.5 | `sonnet` | 2 / 10 | execution; judgement only at effort `high` |
| 4 | Haiku 5.5 | `haiku` | 0.10 / 0.50; 0.50 / 2.50 for prompts over 100k tokens | **chores rung**, no judgement |

| Boss | Delegate to | Consult |
|---|---|---|
| Fable | `opus` judgement, `sonnet` execution, `haiku` mechanical and chores | nobody |
| Opus | `sonnet` judgement (`high`) and execution (`medium`), `haiku` mechanical and chores | `fable` (consent) |
| Sonnet | `haiku` mechanical, chores, small fully specified execution; the rest yourself | `opus`, then `fable` (consent) |
| Haiku | nobody | `sonnet`, then `opus`, then `fable` (consent) |

Mythos is for approved organisations and is never a target. Limit: 4 subagents
at once.

What that means for cost: Haiku is about 40 times cheaper than Opus (8 times once
its context passes 100k tokens, so split very large reads), and two calls are
already worth delegating. At effort `low` Haiku more often stops early or skips a
check: use `medium` for anything that edits or verifies. Sonnet is only half the price of Opus and a
subagent starts with a large fixed context (about 40k tokens measured), so give
Sonnet whole pieces of work, not single steps.

## Delegate

`Agent` with `model`, `effort` (`low`, `medium`, `high`), `subagent_type` and a
self-contained `prompt`.

- `subagent_type`: `Explore` for read-only searches and orientation,
  `general-purpose` for work that edits or runs things. Never `fork`: a fork runs
  on the boss's model and ignores `model`.
- Always pass `model`; without it the subagent inherits the boss's.
- Independent assignments go out in one message and run in parallel in the
  background; each reports when it ends.
- Parallel writers that might touch the same files: `isolation: "worktree"`.
- Corrections and follow-ups: `SendMessage` to the agent's ID.
- `model` takes an alias, not a full ID. According to the documentation `opus`
  and `sonnet` run 5.6 from 2.1.354 on; older versions run 5.5. An alias of your own family runs your exact
  version. Name a version in a report only if you saw it in `modelUsage`.

## Consult upward

The same `Agent` call with the next rung up, `effort: "high"`, never `fork`. The
subagent sees only the prompt, so the question carries the context. Advisor:
"answer in a few hundred words, no tools". Expert: "read-only, report at most 40
lines".

The built-in advisor (`/advisor`, `advisorModel`, `--advisor`) is deprecated and
is switched off on 2027-01-05. Use it only if the user already turned it on; do
not suggest it.

## Pitfalls

- Start agents only when the user or their standing instructions asked for
  orchestrator mode. If the session forbids agents, work alone.
- Leave the `name` parameter out; calls with it have failed in some versions.
- Never read a background agent's transcript file; wait for its report.
- Permission guards can also block a subagent's production reads; do those
  yourself.
- Do not ask a subagent to write out its reasoning; Haiku may refuse. Ask for
  the result and the evidence.
- Subagents may refuse to write report files. Ask for the text and save it
  yourself if it must be kept.
- Cowork and cloud sessions do not read the personal skills folder.
