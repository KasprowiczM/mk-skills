# Changelog

All notable changes to this project are documented here.
The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and
the project uses [Semantic Versioning](https://semver.org/).

## [Unreleased]

## [0.9.1] - 2026-12-27

### Changed
- `mk-progress`: a stronger rules-file snippet, now three lines. In live tests the 0.9.0 wording was too weak: Grok Build kept no list for a task it judged simple. Replace the old lines in your rules file.
- `mk-progress`: a tool whose schema is loaded on demand counts as existing, and a task that looks simple still gets the list.
- `mk-progress` notes: Grok Build loads the todo tool on demand and takes global rules from `~/.grok/rules/`; in Codex 0.179.0 the `update_plan` switch and its off default are now confirmed by live runs. Single runs on a trivial task, recorded in `EVIDENCE.md`.

## [0.9.0] - 2026-12-27

### Added
- `mk-progress` skill: the portable form of the MK Progress mod for Codex, Antigravity and Cursor. It keeps the plan in the harness's native checklist, or as text with a progress line. It covers the CLI, desktop and IDE surfaces of each (only the `codex`, `cursor-agent` and `agy` CLIs had a live run). It has no marketplace entry: in Claude Code the mod does this.

### Changed
- `scripts/check.sh`: a skill folder is accepted without a marketplace skill entry when a mod of the same name exists; `GEMINI.md` counts as a rules file, not a missing skill file.

### Fixed
- `scripts/check.sh`: no silent exit 1 when the last folder under `skills/` has no `SKILL.md`; a plugin with an empty `skills` array counts as a mod with and without `jq`; the count line reads correctly for one skill.

## [0.8.1] - 2026-12-22

### Fixed
- `mk-boss` on Antigravity: the helper definitions list their `tools`. Without the list Antigravity gives a subagent only a small read-only set, so `mk-boss-flash` could neither edit files nor run commands. Reinstall with `--force` to replace the old helper files.

## [0.8.0] - 2026-12-22

### Added
- `mk-boss`: a "delegate or do it yourself" rule based on the price difference and the subagent start-up cost; a fixed assignment form; how to write for each rung; no polling; an explicit precedence rule (conversation, then your standing instructions or a "Local settings" section, then the skill).
- `skills/mk-boss/EVIDENCE.md`: test records and how to update a ladder.
- `scripts/check.sh`: strict YAML check of the frontmatter of skills and helpers, and of the files a skill names (needs PyYAML or `uv`).

### Changed
- `mk-boss`: current models (Claude Opus 5.6 and Sonnet 5.6; GPT-6.3 Astra; Gemini Helium, Carbon above Neon; Grok 4.7 and Composer 2.5 with an Opus 5.6 advisor). Argon is gone.
- `mk-boss`: each `harness/<name>.md` holds its own ladder tables, calls and pitfalls. At start the boss reads two files (about 13 KB) instead of three (about 36 KB). Sections were renumbered; ladder editing moved from the skill to `EVIDENCE.md` ("Updating a ladder").
- `mk-boss` on Antigravity: `mk-boss-pro` is a second opinion, not an upward helper; upward calls go through one-shot `agy --model`.
- `mk-boss` on Claude Code: upward calls use the `Agent` tool with the next model up; the built-in advisor is deprecated (switched off on 2027-01-05) and is no longer recommended.
- `mk-prompt`: instructions and questions name all four harnesses, not only Claude Code; an orchestrator or skill-finding skill is named only in the "Working mode" section; chat use ignores the JSON format of `questions.md`. The default model stays `sonnet`: in a small comparison on 2026-12-22 (3 drafts) Haiku 5.5 kept a deadline the draft had corrected and mixed Polish and English headings, and effort `low` was no faster than the default.
- mk-progress 0.10.0: the Code tab's task list feeds the bar; `/clear` and resume drop the earlier chat's plan and cards; while the bar is hidden the mod sends no reminder nudges and runs no ticker or poll (the short plan instruction stays); the bar is still when nothing is working; fixes for simultaneous task calls and duplicate cards.
- README (EN, PL), `docs/harnesses.md`, CONTRIBUTING: in line with the current skills and test results (explicit-only triggers, invocation per install route, script and Quick Action paths, no per-skill versions).

### Removed
- `skills/mk-boss/ladders.toml`. If you edited it, move your changes into `harness/<name>.md`. Reinstall with `--force`: without it `install.sh` keeps the old skill and helper files.

### Fixed
- `mk-boss` on Codex: a stronger model is asked with `fork_turns: "none"`; a full-history fork ignores the chosen model.
- `mk-boss`: the frontmatter was invalid YAML (unquoted colon in the description), so a harness with a strict parser could drop the skill.

## [0.7.1] - 2026-11-21

### Changed
- mk-progress 0.9.6: the main task bar above the prompt is purple (`🟪` cells on `⬜`, via a `brand` mode of the shared `cacheStyleBar`); the tip still blinks while a step is in progress, a finished plan is all purple and still. Subagent card bars keep green/yellow/red.

## [0.7.0] - 2026-11-21

### Added
- Every skill is now a Claude Code plugin in the same marketplace: `mk-boss` and `mk-prompt` (root-source entries listing `./skills/<name>`, no file duplication, no version so each push is an update).
- `scripts/claude-plugins.sh` (install, update, list for chosen or all plugins) and `scripts/check.sh` (validate, test the mod, match skills to marketplace entries).
- CONTRIBUTING: checklists for adding a skill and a mod, version rules, how publishing works.
- README (EN, PL): one "Claude Code: plugins" section with install, update and auto-update.

### Changed
- mk-progress now lives only in this repo (standalone repo retired); its README is the full mod README, installation via this marketplace; version kept only in `plugin.json`; description corrected (task bar in the Cache style, no longer purple).

## [0.6.5] - 2026-11-21

### Changed
- mk-progress 0.9.5: every bar (task bar above the prompt, subagent cards) drawn in the Cache style: 10 emoji cells 🟩/🟨/🟥 with ⬜ empty, green/yellow/red by state, only the tip of a working bar blinks.

## [0.6.4] - 2026-11-21

### Changed
- mk-progress 0.9.4: blink is an eye-only overlay; slimmer crab (terminal 7 by 3 with thin box-drawing limbs, Svg 21 by 18 px with thin leg and arm strokes).

## [0.6.3] - 2026-11-21

### Changed
- mk-progress 0.9.3: the whole original 9 by 3 Clawd is drawn on every surface (Svg 27 by 18 px); only the claws and legs animate.

## [0.6.2] - 2026-11-21

### Changed
- mk-progress 0.9.2: finished bar parts are half as thick (task bar fill 12 px over an 8 px track; card done and stopped bars 9 px over a 6 px running track).

## [0.6.1] - 2026-11-21

### Changed
- mk-progress 0.9.1: Clawd crab redrawn from the original frames (27 by 18 px in Svg, a redesigned 5 by 2 copy in the terminal); one thickness rule for bars (task bar 8 px, finished 24 px, static; card bars 6 px working, 18 px done); animation only over the unfinished part.

## [0.6.0] - 2026-11-21

### Changed
- mk-progress 0.9.0: half-size Clawd crab with a `#N` seat tag; step history on cards with an "all N steps" toggle; expandable plan list on the task bar and a "Tasks" group in the pane; thick line = done, thin line = working; 0.7.0 card and header labels restored.

## [0.5.0] - 2026-11-21

### Added
- Added mk-progress mod (0.8.0): `plugins/mk-progress/` plus `.claude-plugin/marketplace.json`.
  Install with `/plugin marketplace add KasprowiczM/mk-skills` and
  `/plugin install mk-progress@mk-skills`.

## [0.4.0] - 2026-11-21

### Added
- `mk-prompt`: before writing, the agent asks 0-3 clarifying questions about real
  gaps only (contradictions or a missing must-know fact), each with 2-3 short
  options; the rules are in the new `skills/mk-prompt/questions.md`. A skipped
  question goes under the open questions.
- `mk-prompt`: an explicit refine loop. Notes added to the prompt are merged into
  the section they belong to, only new gaps are asked about, and the whole
  updated prompt is shown again.

### Changed
- `skills/mk-prompt/instructions.md`: accepts `<current_prompt>`, `<additions>` and
  `<answers>` blocks besides `<draft>`; skipped answers go under the open
  questions. `scripts/structure.sh` is unchanged and stays non-interactive (no
  questions).

## [0.3.0] - 2026-11-19

### Changed
- Renamed `mk-orkiestra` to `mk-boss` (folder `skills/mk-boss/`; helpers
  `mk-boss-composer`, `mk-boss-advisor`, `mk-boss-flash`, `mk-boss-pro`) and
  `mk-ustrukturyzuj-prompt` to `mk-prompt` (folder `skills/mk-prompt/`). The old
  trigger phrases (orkiestra, szef orkiestry, ustrukturyzuj prompt, prompt
  master, ...) still work; `mk-boss`, "boss mode" and `mk-prompt` were added.
  The macOS Quick Action keeps the service name "Ustrukturyzuj prompt".
- `uninstall.sh` also recognises and removes entries recorded by 0.2.x under
  the old names.

### Upgrading from 0.2.x
Run `uninstall.sh` (the old one from the 0.2.x checkout, or the 0.3.0 one, which
recognises the old names), or remove `mk-orkiestra`, `mk-ustrukturyzuj-prompt`
and the four `mk-orkiestra-*` helper files by hand; then install 0.3.0 and
re-run `install-quick-action.sh --force` so the Quick Action points at the new
path.

## [0.2.0] - 2026-11-19

### Added
- `mk-orkiestra`: consulting a stronger model upward (advisor or expert) at six
  defined triggers, with a budget of three calls per stage and consent for a
  top rung marked `consent = true`; a Sonnet-over-Haiku execution exception; a
  section on which model to start on; upward calls in the final report.
- `ladders.toml` (version 2): `judgement` and `consent` per rung, an
  `[<harness>.up]` table per harness with live-test results, new example models
  (Gemini 4 Neon, GPT-6.2 Astra and Sol, tier-grouped Codex rungs), Cursor's
  Claude-family ladder and the slugs the Task tool accepts.
- Helpers `mk-orkiestra-advisor` (Cursor) and `mk-orkiestra-pro` (Antigravity),
  installed and removed by `install.sh` and `uninstall.sh`.
- `mk-ustrukturyzuj-prompt`: an optional list of available skills (built by
  `scripts/structure.sh` from `PROMPT_MASTER_SKILLS_DIR` or the harness skills
  folder), up to four specialists under "Role", skill names under "Tools and
  resources", and a "Working mode" section for multi-stage tasks.
- README: consultation upward, the Claude Code advisor, and per-harness test
  status for delegation down and consultation up.

### Changed
- `mk-orkiestra` section numbering: the ladder-editing section is now 11.
- Harness guides gained an "Upward" part; test results are stated as facts about
  each product and version.

## [0.1.0] - 2026-11-19

### Added
- `mk-orkiestra`: orchestrator mode for multi-step work. The session's model is
  the boss; it plans, delegates down a model ladder to cheaper subagent models,
  and verifies results. Includes example model ladders (`ladders.toml`), notes
  for Claude Code, Codex, Antigravity and Cursor, and helper agent definitions
  for Antigravity and Cursor.
- `mk-ustrukturyzuj-prompt`: turns rambling or dictated text into one short,
  well-structured prompt to review before sending. Includes `scripts/structure.sh`
  (stdin to stdout; needs the Claude Code CLI) and `scripts/install-quick-action.sh`
  (macOS Services Quick Action).
- `install.sh` and `uninstall.sh` (copy or symlink; `--dry-run`, `--force`;
  never overwrites without `--force`).
- English and Polish READMEs, CONTRIBUTING, SECURITY, MIT license.

[Unreleased]: https://github.com/KasprowiczM/mk-skills/compare/v0.9.1...HEAD
[0.9.1]: https://github.com/KasprowiczM/mk-skills/compare/v0.9.0...v0.9.1
[0.9.0]: https://github.com/KasprowiczM/mk-skills/compare/v0.8.1...v0.9.0
[0.8.1]: https://github.com/KasprowiczM/mk-skills/compare/v0.8.0...v0.8.1
[0.8.0]: https://github.com/KasprowiczM/mk-skills/compare/v0.7.1...v0.8.0
[0.4.0]: https://github.com/KasprowiczM/mk-skills/compare/v0.3.0...v0.4.0
[0.3.0]: https://github.com/KasprowiczM/mk-skills/compare/v0.2.0...v0.3.0
[0.2.0]: https://github.com/KasprowiczM/mk-skills/compare/v0.1.0...v0.2.0
[0.1.0]: https://github.com/KasprowiczM/mk-skills/releases/tag/v0.1.0
