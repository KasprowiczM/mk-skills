# Harness notes

Details that would make the README too long. For paths, invocation and the
test status of `mk-boss` per harness see the table in
[README.md](../README.md). Test results were recorded on 2026-12-22 (Claude Code
2.1.355, codex-cli 0.179.0, agy 1.6.2, cursor-agent 2.0.25). Ladders, calls and
pitfalls are in `skills/mk-boss/harness/<name>.md`; what was and was not tested
is in [`EVIDENCE.md`](../skills/mk-boss/EVIDENCE.md).

## Claude Code (CLI and desktop Code tab)

- Skills: `~/.claude/skills/<name>/SKILL.md`. Not read by Cowork or cloud
  sessions (per the docs). Start a new session after installing.
- Delegation down: tested (`Agent` tool with `model`; `effort` sets the level).
- Consultation up: tested with `Agent` and the next model up. The built-in
  advisor is deprecated and is switched off on 2027-01-05; do not turn it on.
  A Fable call can bill usage credits and needs your yes.
  Not tested: upward call to Fable, desktop Code tab.

**Task lists** (`mk-progress`): the MK Progress mod does it. Without the mod:
`TaskCreate` / `TaskUpdate`, left out by default on newer models unless
`CLAUDE_CODE_ENABLE_TODO_TOOLS=1`.

## Codex (CLI and ChatGPT/Codex desktop)

- Skills: `$HOME/.agents/skills`. Mention a skill with `$mk-boss` (CLI/IDE)
  or `@` (ChatGPT), or let Codex pick it by description.
- Delegation down: tested. The skill delegates with `spawn_agent`, choosing the
  model per call; no helper file is needed.
- Consultation up: tested. `spawn_agent` naming a stronger model ran on that
  model (with `fork_turns: "none"`; the session logs record it), and the
  `codex exec` fallback answered. Desktop app untested.

**Task lists** (`mk-progress`): `update_plan`. Reported off by default since 0.152.0;
turn it on with `[tools.update_plan] enabled = true` in `~/.codex/config.toml`.
Covers the CLI, the ChatGPT desktop app and the IDE extension; only the CLI had
a live run.

## Antigravity (IDE and `agy`)

- Skills: `~/.gemini/config/skills`. The CLI also reads
  `~/.gemini/antigravity-cli/skills` and `~/.gemini/skills`; the App does not.
  Run `/skills reload` or start a new conversation after installing.
- Antigravity chooses a subagent's model from an agent definition
  (`model: inherit|flash|pro`), not from the call. `mk-boss` therefore ships
  `helpers/antigravity/mk-boss-flash.md` (delegation down) and
  `helpers/antigravity/mk-boss-pro.md` (a read-only second opinion, not a
  stronger model). Subagent
  definitions live in `~/.gemini/config/agents/`, outside the skill folder, so
  `install.sh` copies (or links) the files there. Manual step without the
  installer: `cp skills/mk-boss/helpers/antigravity/*.md ~/.gemini/config/agents/`
- Delegation down: tested for the flash helper in the CLI. In tests `flash` ran
  as Hydrogen at high effort, `pro` as Helium at xhigh.
- Consultation up: goes through a one-shot
  `agy --model <stronger id> --mode plan -p="<question>"`, tested in the CLI.
  Model lists differ by account. IDE and Orchestrator models untested.

**Task lists** (`mk-progress`): `update_steps`; `agy` shows `N/M steps` under the
status line. Covers `agy`, the IDE and the desktop app; only `agy` had a live
run.

## Cursor (IDE and `cursor-agent`)

- Skills: `~/.cursor/skills`. Cursor also reads `~/.agents/skills`,
  `~/.claude/skills` and `~/.codex/skills`, and subagent definitions from
  `~/.claude/agents` and `~/.codex/agents`; install into one place only.
- Subagent definitions live in `~/.cursor/agents/`. `install.sh` copies
  `helpers/cursor/mk-boss-composer.md` and
  `helpers/cursor/mk-boss-advisor.md` there. Manual step without the
  installer: `cp skills/mk-boss/helpers/cursor/*.md ~/.cursor/agents/`
- Since December 2026 `cursor-agent` can be the same program as `grok` (Grok
  Build).
- Delegation down: partly tested. Task `model` was accepted in `cursor-agent`
  from a Composer boss; no run from a higher boss.
- Consultation up: tested in `cursor-agent` (Task `model` with the effort in the
  slug, and an advisor helper by name). IDE and Fable untested.

**Task lists** (`mk-progress`): `todo_write`; `Ctrl+T` shows the todos pane in the CLI.
Covers Cursor / Grok Build (desktop app, `cursor-agent`, `grok`); only
`cursor-agent` had a live run. Sources for all four:
[`EVIDENCE.md`](../skills/mk-progress/EVIDENCE.md), checked 2026-12-27.

## Editing the model ladders

Follow "Updating a ladder" in
[`EVIDENCE.md`](../skills/mk-boss/EVIDENCE.md): list your models, edit the two
tables in `skills/mk-boss/harness/<name>.md` (and the `model:` line of a helper
definition), then reinstall with `--force`. With `--link` the installed skill is
your checkout, so edits apply immediately.
