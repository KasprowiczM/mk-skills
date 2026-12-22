# Boss mode in Cursor (IDE and `cursor-agent` CLI)

Ladder checked 2026-12-22 with cursor-agent 2.0.25. The IDE is untested. Since
December 2026 `cursor-agent` can be the same program as `grok` (Grok Build): use
`-m <model> --effort <level>`, there is no `--mode` flag.

## Ladder

| Rung | Task `model` value | Notes |
|---|---|---|
| Fable 5.2 | `claude-fable-5-2-high` | judgement; **consent**; slug not run |
| Opus 5.6 | `claude-opus-5-6-high` | judgement |
| Sonnet 5.6 | `claude-sonnet-5-6-high` | execution, judgement |
| Grok 4.7 | `grok-4.7-medium` | judgement; boss of the Grok pairing |
| Composer 2.5 | `composer-2.5` | **chores rung** |

| Boss | Delegate to | Consult |
|---|---|---|
| Grok 4.7 | `mk-boss-composer`: execution, mechanical, chores; judgement yourself | `mk-boss-advisor` (Opus 5.6), then Fable (consent) |
| Composer 2.5 | nobody | `mk-boss-advisor`, then Fable (consent) |
| Fable | `claude-opus-5-6-high` judgement, `claude-sonnet-5-6-high` execution, `composer-2.5` mechanical and chores | nobody |
| Opus | `claude-sonnet-5-6-high` execution and judgement, `composer-2.5` mechanical and chores | Fable (consent) |
| Sonnet | `composer-2.5` mechanical and chores; the rest yourself | `mk-boss-advisor`, then Fable (consent) |
| any other model | nobody, unless the user names the subagent model | `mk-boss-advisor`, then Fable (consent) |

Grok and the Claude models are two separate ladders over Composer; neither
delegates to the other. `cursor-agent models` lists more (Haiku 5.5, GPT-6,
Gemini). Their relative cost in Cursor is unknown, so use them only if the user
says so. Limit: 2 subagents at once; they share one checkout.

## Delegate

Task tool with `subagent_type: "mk-boss-composer"`, or
`/mk-boss-composer <assignment>`. In `cursor-agent` Task also takes `model`.

- `model` needs the slug **with** the effort (`claude-sonnet-5-6-high`); the base
  name that `cursor-agent models` prints is refused.
- Never use an undefined helper: it inherits the boss's model. The definitions
  are in `helpers/cursor/`; Cursor reads them from `~/.cursor/agents/`
  (`install.sh` puts them there).
- Several Task calls in one message run in parallel; each writer gets its own
  files. Subagents nest one level only.
- Corrections and follow-ups: "Resume agent <id> and ...".
- Composer's effort cannot be set.

## Consult upward

`mk-boss-advisor` (`claude-opus-5-6-high`, read-only), or Task with that `model`.
An Opus boss does not use it (its own rung): it asks Fable through Task `model`.
The answer begins with `Running on: <model>`. If that names your own model, the
plan blocked the stronger one and Cursor fell back silently: tell the user and do
not count it as a consultation.

## Pitfalls

- With `--permission-mode plan` a Composer boss refused to start subagents; use
  the default mode.
- On a legacy request-based plan without Max Mode every subagent runs on
  Composer, whatever the definition says.
- Do not ask Grok or Composer to print all model slugs: both looped.
