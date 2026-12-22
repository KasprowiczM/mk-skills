# Evidence and maintenance

Not needed while working. Read it to update a ladder or to see how a claim in
`harness/*.md` was established. All tests below are from 2026-12-22, headless,
with read-only prompts.

## What was tested

| Harness | Confirmed | Not tested |
|---|---|---|
| Claude Code 2.1.355 | A Sonnet 5.6 session called `Agent` with `opus`, `sonnet` and `haiku` in one message; `modelUsage` listed `claude-opus-5-6`, `claude-sonnet-5-6`, `claude-haiku-5-5`. Per documentation the aliases run 5.6 from 2.1.354. One Opus subagent started with about 40k tokens of context | upward call to Fable |
| codex-cli 0.179.0 | A Terra session spawned `gpt-6.3-astra` and `gpt-6-luna` with `fork_turns: "none"`; the session logs (`~/.codex/sessions/<date>/rollout-*.jsonl`, field `"model"`) record each on the model named. The `codex exec` fallback with `gpt-6.3-astra` answered | desktop app. `fork_turns: "all"` cannot be combined with a chosen model, according to the tool text in this version |
| agy 1.6.2 | `invoke_subagent` with the flash and pro helpers from Helium, Neon and Carbon bosses, on two accounts: `flash` ran as `gemini-4-hydrogen-tiered-high`, `pro` as `gemini-helium-tiered-xhigh` (subagent transcript, field `"model"`). One-shot questions to `gemini-4-neon-high`, `gemini-4-carbon-high`, `gemini-4-carbon-medium` answered in 22 to 28 s, about 20k tokens each; `claude-opus-5-5-high` answered too | IDE, Orchestrator models |
| cursor-agent 2.0.25 | Task with `claude-opus-5-6-high`, `claude-opus-5-6-medium`, `claude-sonnet-5-6-high`, `grok-4.7-medium` from a Composer boss; `modelUsage` in `--output-format json` lists each. An advisor helper ran by name as `subagent_type` | IDE, Fable slugs |

The Antigravity and Cursor runs in the table used definitions with the same
models but other names. Under the present names, also on 2026-12-22:
`mk-boss-flash` from a Neon boss (`--mode auto`) ran a command and wrote a file,
and `mk-boss-composer` ran by name from a Composer boss. Before 0.8.1 the flash
helper had no `tools` list and could only read. `mk-boss-pro` and
`mk-boss-advisor` were not run under these names.

Model lists were read from `codex debug models`, `agy models` and
`cursor-agent models`; Claude Code has no list command. Antigravity lists differ
by account: one listed only Helium and Hydrogen, another also Carbon, Neon,
Claude 5.5 and two Orchestrator models.

## Where the order comes from

- **Claude, Codex, Antigravity:** vendor list prices on 2026-12-22
  (platform.claude.com, developers.openai.com, aistudio.google.com).
  Subscription limits may weigh models differently. Sol above Terra in capability
  is an assumption.
- **Cursor:** Grok as boss over Composer is a chosen pairing and relative cost
  is an assumption; the Claude rungs follow the Claude order.
- **Break-even in section 2 of the skill:** an estimate, not a measurement. A
  boss turn costs roughly its whole context at the cached-input price (5% of the
  input price on Opus and Sonnet 5.6, 2.5% on Fable 5.2, 10% on Haiku 5.5), a
  subagent costs its start-up context once plus its own turns. For a rung at half the
  boss's price that pays off after a handful of turns; for one at a fortieth,
  almost at once.
- **Judgement marks:** practice, not a benchmark.
- **Haiku effort and wording:** Anthropic's guide "Prompting Claude Haiku 5.5".
- **Condensed skill against the previous long one (one run each, an Opus boss,
  the same three-part task):** both passed; total cost was about equal (0.59 and
  0.57 USD), the boss's share 0.30 against 0.34 USD. Expect a gain in long
  sessions, not in small tasks; that part is not measured.

## Updating a ladder

1. List the models your harness really offers: `codex debug models`,
   `agy models`, `cursor-agent models`; in Claude Code `/model`.
2. Edit the two tables in `harness/<name>.md`: rungs from the most capable and
   expensive to the cheapest, exact IDs, then who delegates to whom. Update the
   "checked" date and version.
3. If a helper names the model, change the `model:` line in `helpers/` too.
4. Test one delegation and read which model really ran (see the table above for
   where each harness records it). A model's own statement of its name is not
   evidence.
5. Record the result here. Mark what you did not test.
