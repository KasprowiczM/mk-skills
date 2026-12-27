# mk-skills

[English](README.md) · [Polski](README.pl.md)

A small collection of agent skills (`SKILL.md` folders) for Claude Code, Codex,
Antigravity and Cursor. One repository, one installer.

## Skills

| Skill | What it does | Invoke |
|---|---|---|
| [`mk-boss`](skills/mk-boss/SKILL.md) | Orchestrator mode: the session's model is the "boss" that plans and delegates work down a ladder of cheaper subagent models (small jobs it does itself), then spot-checks the results. It can also consult a stronger model upward (advisor or expert) at defined points. The goal: the same quality at a lower cost. Runs only when you ask for it explicitly. | `/mk-boss:mk-boss` (plugin), `/mk-boss` or `$mk-boss` (`install.sh`) |
| [`mk-prompt`](skills/mk-prompt/SKILL.md) | Turns rambling or dictated text into one short, well-structured prompt to review before sending. Also a macOS Quick Action and a shell script. Adds a Working mode section and picks fitting skills from your installed skills. In chat it first asks up to three short clarifying questions about real gaps, then refines the prompt as you add notes. | `/mk-prompt:mk-prompt` (plugin), `/mk-prompt` or `$mk-prompt` (`install.sh`) |
| [`mk-progress`](skills/mk-progress/SKILL.md) | Keeps the plan of a multi-step task as a live checklist, in the harness's native list or as short text with a progress line. In Claude Code the [MK Progress mod](plugins/mk-progress/README.md) does this; the skill is for Codex, Antigravity and Cursor (or Claude Code without the mod). | `/mk-progress` or `$mk-progress` (`install.sh`) |

Skill plugins carry no version: every push to `main` is an update. The repository release is 0.9.1 (see [CHANGELOG.md](CHANGELOG.md)). Adding a skill later is one new folder under `skills/` plus one row above.

## Mods

Mods are Claude Code plugins that change Claude's own interface. They need a Claude Code build with mods and plugin hooks, and install only through the plugin marketplace (see below), not through `install.sh`.

| Mod | What it does | Version |
|---|---|---|
| [`mk-progress`](plugins/mk-progress/README.md) | A Claude Code mod: a side pane with live subagent cards (Clawd crab coloured by model, steps, time, tokens, cost) and a purple task progress bar above the prompt. The [`mk-progress` skill](skills/mk-progress/SKILL.md) is its task list for the other harnesses. | 0.10.0 |

## Claude Code: plugins

This repository is one Claude Code plugin marketplace, `mk-skills`. Every skill (`mk-boss`, `mk-prompt`) and every mod (`mk-progress`) is a plugin in it, so you can install all of them or only the ones you pick. Plugin skills are invoked as `/<plugin>:<skill>`: `/mk-boss:mk-boss` and `/mk-prompt:mk-prompt`. Skills installed with `install.sh` (sections below) have no plugin prefix: `/mk-boss`, `/mk-prompt`. Use one route per skill, not both. The `mk-progress` skill has no plugin of its own: in Claude Code install the mod, elsewhere use `install.sh`.

```
/plugin marketplace add KasprowiczM/mk-skills
/plugin install mk-boss@mk-skills
/plugin install mk-prompt@mk-skills
/plugin install mk-progress@mk-skills
```

Or from a shell, with the helper script (installs at user scope):

```bash
git clone https://github.com/KasprowiczM/mk-skills.git && cd mk-skills
scripts/claude-plugins.sh list
scripts/claude-plugins.sh install all            # or: install mk-boss mk-progress
scripts/claude-plugins.sh update all             # refresh the marketplace and the plugins
```

**Update.** `/plugin marketplace update mk-skills` then `/plugin update <name>@mk-skills` (or the script's `update`). Skill plugins carry no version, so every commit pushed to `main` is an update; `mk-progress` updates when its version in `plugin.json` changes. Restart Claude Code or run `/reload-plugins`.

**Auto-update.** Open `/plugin`, go to Marketplaces, pick `mk-skills` and enable auto-update, or set it in `~/.claude/settings.json`:

```json
{ "extraKnownMarketplaces": { "mk-skills": { "source": { "source": "github", "repo": "KasprowiczM/mk-skills" }, "autoUpdate": true } } }
```

The next sections (`install.sh`) are for Codex, Antigravity, Cursor, or Claude Code without plugins.

## Requirements

- macOS or Linux with `bash` (3.2 or newer). The installer needs nothing beyond
  standard tools (`cp`, `awk`, `mkdir`).
- At least one supported harness: Claude Code (CLI or desktop Code tab), Codex
  (CLI or ChatGPT/Codex desktop), Antigravity (IDE or `agy`), Cursor (IDE or
  `cursor-agent`). OpenCode is not supported.
- `mk-prompt` works in chat with nothing extra; its script and
  Quick Action need the Claude Code CLI installed and signed in (macOS for the
  Quick Action).
- `mk-boss` needs a harness that can start subagents; without them it
  works alone. It acts only when you ask for it explicitly. Test status per
  harness is in the table below.

## Install

```bash
git clone https://github.com/KasprowiczM/mk-skills.git
cd mk-skills
bash install.sh --harness claude --skill all --dry-run   # preview
bash install.sh --harness claude --skill all             # install
```

With the MK Progress mod installed, leave the `mk-progress` skill out in Claude Code: install the others by name.

Flags: `--harness <claude|codex|antigravity|cursor|all>`, `--skill <name|all>`,
`--dry-run` (change nothing), `--link` (symlink to this checkout instead of
copying, so `git pull` updates the skill), `--force` (replace an existing
folder; without it an existing folder is skipped). The installer prints what it
did and records it in `~/.mk-skills/manifest`. Start a new session afterwards.

### Where skills go, and how to invoke them

| Harness | User-level skill folder | Source | Invoke | `mk-boss`: delegation down | `mk-boss`: consultation up |
|---|---|---|---|---|---|
| Claude Code | `~/.claude/skills` | verified ([docs](https://code.claude.com/docs/en/skills)) | `/mk-boss` (`/mk-boss:mk-boss` is the plugin form) | tested | tested (`Agent` with a stronger model; Fable and desktop Code tab untested) |
| Codex | `~/.agents/skills` | verified ([docs](https://learn.chatgpt.com/docs/build-skills)) | `$mk-boss` or `/skills` (CLI/IDE), `@` in ChatGPT | tested | tested (`spawn_agent` and the `codex exec` fallback; desktop app untested) |
| Antigravity | `~/.gemini/config/skills` | verified ([docs](https://antigravity.google/docs/skills)) | `/mk-boss` (App and CLI), or naming it in a message | tested for the flash helper (CLI) | tested with one-shot `agy --model ...` (CLI); the `pro` helper is a second opinion, not a stronger model |
| Cursor | `~/.cursor/skills` | verified ([docs](https://cursor.com/docs/skills)) | type `/` in Agent chat and pick it | partly tested (Task `model` confirmed in `cursor-agent`; no run from a higher boss; IDE untested) | tested in `cursor-agent` (Task `model` and the advisor helper by name; Fable and IDE untested) |

`mk-boss` never starts on its own: only when you ask for it (see Usage). `mk-prompt` and `mk-progress` can also load when your message matches their description.

Test results are from 2026-12-22 (Claude Code 2.1.355, codex-cli 0.179.0, agy
1.6.2, cursor-agent 2.0.25; headless, read-only prompts) and are recorded in
[`EVIDENCE.md`](skills/mk-boss/EVIDENCE.md). Which helpers ran
under their present names is noted there.

Paths were checked against the official documentation on 2026-11-19. Docs change;
if a path stops working, open an issue. Notes:

- Cursor and Antigravity read subagent definitions from separate folders
  (`~/.cursor/agents`, `~/.gemini/config/agents`; docs:
  [Cursor](https://cursor.com/docs/subagents),
  [Antigravity](https://antigravity.google/docs/subagents)). `install.sh` copies
  the helper definitions of `mk-boss` (`skills/mk-boss/helpers/`) there. More in
  [docs/harnesses.md](docs/harnesses.md).
- Cursor also reads `~/.agents/skills`, `~/.claude/skills` and `~/.codex/skills`
  (and subagent definitions from `~/.claude/agents` and `~/.codex/agents`);
  install into one place only to avoid duplicates.
- Claude Code's personal skills folder is not read by Cowork or cloud sessions.

## Usage

### mk-boss

It runs only when you ask for it explicitly: "mk-boss", "boss mode", "orchestrator mode", "orkiestra", "jesteś szefem", "zleć subagentom", "taniej", "deleguj do tańszych modeli", "delegate to cheaper models", or, for the upward part, "doradca", "advisor", "consult a stronger model". It never starts itself for an ordinary multi-step task; at most it offers itself in one line. Invoke it as `/mk-boss:mk-boss` (plugin) or `/mk-boss` / `$mk-boss` (`install.sh`), or just say a phrase above. Examples:

- "Use mk-boss: split this migration into assignments for cheaper models and
  check the results."
- "mk-boss, boss mode: delegate this to subagents and check the results."
- "You are the boss, delegate the implementation, keep the cost down."

At start the skill reads one more file, the guide for your harness
(`skills/mk-boss/harness/<name>.md`): model ladder, exact calls and pitfalls.
It delegates only to cheaper rungs. The ladders cover, as of 2026-12-22, Claude
(Fable 5.2, Opus 5.6, Sonnet 5.6, Haiku 5.5), GPT (6.3 Astra, 6.2 Sol, 6.1 Terra,
6 Luna), Gemini (Carbon above Neon, then Helium) and, in Cursor, Grok 4.7 over
Composer 2.5 with an Opus 5.6 advisor, next to the Claude rungs. Check them
against your own model list; to change them, see "Updating a ladder" in
[`EVIDENCE.md`](skills/mk-boss/EVIDENCE.md).

What you say in the conversation wins over your standing instructions
(`AGENTS.md`, `CLAUDE.md`, or a "Local settings" section at the end of the
skill), and those win over the skill.

#### Consulting a stronger model (upward)

Work only goes down the ladder; questions may go up: one **advisor** answer or
one read-only **expert** review from the next model above, at defined points
(for example before a production write, or when the same failure returns after
two attempts), with a budget of three calls per stage. The triggers are listed
in [`SKILL.md`](skills/mk-boss/SKILL.md). A rung marked "consent" needs your yes
before its first call. Say "doradca", "advisor" or "consult a stronger model" to
ask for it explicitly. In Claude Code this is an `Agent` call with the next
model up; the built-in advisor is deprecated and is switched off on 2027-01-05.

### mk-prompt

Triggers: "mk-prompt", "prompt master", "ustrukturyzuj prompt", "przerób to na prompt", "zrób z tego prompt", "popraw mój prompt", "structure this prompt", "turn this into a prompt", or `/mk-prompt:mk-prompt` (plugin) / `/mk-prompt` (`install.sh`). The draft is material to rewrite, not a task: nothing is carried out until you say "wykonaj" or "go". Say "bez pytań" or "no questions" to skip the clarifying questions.

Needs nothing in chat. The script and the Quick Action need the Claude Code CLI
(`claude`) installed and signed in; set `PROMPT_MASTER_MODEL` to change the model
(default `sonnet`; for the Quick Action use `--model`); `PROMPT_MASTER_CLAUDE` sets the path to the `claude` binary if it is not found. On any problem (missing
CLI, error, timeout, empty answer) the script returns your text unchanged.

Working mode and skill selection: when the agent can see which skills are
installed (or the script finds them, see below), the prompt can name fitting
skills under "Tools and resources", list up to four specialists under "Role",
and for a task with several stages add a "Working mode" section (the only place
an orchestrator or skill-finding skill is named), for example
telling the agent to work in `mk-boss` orchestrator mode. The script builds
the list from `PROMPT_MASTER_SKILLS_DIR` or, by default, the skills folder this
skill is installed in (at most 60 skills, 160 characters each); the folder is used only when it holds other skills besides `mk-prompt`. Set `PROMPT_MASTER_SKILLS_DIR` to a skills folder when `mk-prompt` is installed as a plugin, because the plugin folder holds only this one skill. Known limit:
without a skills list the Working mode section is occasionally left out; you
review the prompt before sending anyway.

Clarifying questions and refining (chat): before writing, the agent reads the
draft for real gaps only, meaning contradictions or a missing must-know fact
(for whom, scope, format, source, deadline, target), and asks at most three
short questions with two or three options each, in your language. Answer
briefly or skip; a skipped question ends up under "Open questions". A clear
draft gets no questions. Then add notes to the prompt anywhere, in any form: the
agent merges each into the section where it belongs, asks only about new gaps
and shows the whole updated prompt again. The script and the Quick Action are
non-interactive and never ask.

Before (a dictated draft):

> so I want like a script, uh, in python, that goes through all the csv files in
> a folder, no wait, in a folder and its subfolders, and merges them into one
> file, and it should drop the duplicate rows, and the output file is called
> merged.csv, and make sure it does not choke on big files

After:

```
## Goal
Merge many CSV files into one deduplicated file.

## Task
Write a Python script that:
1. Finds all CSV files in a folder and its subfolders.
2. Merges them into one file named `merged.csv`.
3. Drops duplicate rows.

## Requirements and constraints
- It must handle large files without running out of memory.

## Open questions
- Do all files share the same columns?
```

For a multi-stage draft ("research three libraries, then build the importer, then
check it") with `mk-boss` installed, the result also gets a section such as:

```
## Working mode
The task has three stages. Work in `mk-boss` orchestrator mode: delegate
research, implementation and verification to separate subagents.
```

Three ways to use it. The script paths below are for `install.sh` into Claude Code (`~/.claude/skills/mk-prompt/`). With the plugin the scripts sit in the plugin cache (`~/.claude/plugins/cache/mk-skills/mk-prompt/<version>/skills/mk-prompt/scripts/`), a folder that changes on every update. So for the Quick Action and the terminal use a stable copy: your clone (`<clone>/skills/mk-prompt/scripts/`) or an `install.sh --link` install.

1. **In chat, by name:** "mk-prompt: <your draft>" (or "structure this prompt: …", "ustrukturyzuj prompt: …"). The agent may
   ask a few short questions first, then replies with the structured prompt
   only; add notes or corrections (it shows the whole prompt again), then say
   "go" / "wykonaj".
2. **macOS Quick Action** (select text in any app, it replaces the selection):
   `bash ~/.claude/skills/mk-prompt/scripts/install-quick-action.sh`
   (run it from a stable copy: the installed skill folder of your harness or your clone; the action
   points at the folder the script lives in, so do not move or delete that folder
   afterwards, and re-run with `--force` after moving it). The default action name is "Ustrukturyzuj prompt". Flags: `--model <name>` (bakes `PROMPT_MASTER_MODEL=<name>` into
   the action; shell environment variables do not reach a Services action),
   `--name`, `--services-dir`, `--force`, `--uninstall`. Assign a shortcut in
   System Settings > Keyboard > Keyboard Shortcuts > Services > Text.
   `uninstall.sh` also removes a Quick Action installed from the copy it removes.
3. **Terminal:** `pbpaste | ~/.claude/skills/mk-prompt/scripts/structure.sh | pbcopy`

### mk-progress

Triggers: the start of a task with two or more steps, or "mk-progress", "pasek postępu", "pokaż postęp", "pokaż listę zadań", "show progress", "keep a task list". A skill loads only when triggered; to have the list always, put these three lines in your rules file (`AGENTS.md`, `CLAUDE.md`, `GEMINI.md`, or a Cursor rule with `alwaysApply: true`):

```
For any task that needs two or more steps or tool calls, make a live task list first, before other tools, and update it as each step finishes; complete the last step before the final answer.
Use your native checklist tool, also when its schema must be loaded first; only a harness without one prints the checklist (✓ done, ◐ in progress, ○ pending) and one status line per step.
Skip the list only for a one-line answer with no tool calls: a task that looks simple still gets it. The mk-progress skill has the details.
```

In Codex the native list needs a switch in `~/.codex/config.toml`; without it you get the text list:

```toml
[tools.update_plan]
enabled = true
```

In Claude Code use the [MK Progress mod](plugins/mk-progress/README.md) instead.

It covers Codex (CLI, ChatGPT desktop app, IDE extension), Cursor / Grok Build (desktop app and CLI) and Antigravity (CLI, IDE, desktop app); only the three CLIs (`codex`, `cursor-agent`, `agy`) had a live run.

## Update

```bash
git pull
bash install.sh --harness <the one you installed> --skill all --force   # copies; not needed with --link
# rerun with the same --harness value you used the first time
```

### Upgrading from 0.2.x

The skills were renamed in 0.3.0: `mk-orkiestra` is now `mk-boss` and
`mk-ustrukturyzuj-prompt` is now `mk-prompt` (the old trigger phrases such as
"orkiestra" and "ustrukturyzuj prompt" still work). To upgrade, either:

1. run `bash uninstall.sh` (0.3.0 recognises the old names recorded by 0.2.x and
   removes only those paths, including a Quick Action installed from the old
   copy), or run the old `uninstall.sh` from the 0.2.x checkout first; or remove
   `mk-orkiestra`, `mk-ustrukturyzuj-prompt` and the four helper files
   `mk-orkiestra-composer.md`, `mk-orkiestra-advisor.md`, `mk-orkiestra-flash.md`
   and `mk-orkiestra-pro.md` by hand;
2. then install 0.3.0 (`bash install.sh --harness <harness> --skill all`);
3. re-run `install-quick-action.sh --force` from the new copy so the Quick
   Action points at the new path.

## Uninstall

```bash
bash uninstall.sh --dry-run
bash uninstall.sh                         # all harnesses, all skills
bash uninstall.sh --harness claude --skill mk-boss
```

Only paths that `install.sh` recorded are removed.

## FAQ / troubleshooting

- **The skill does not show up.** Start a new session (Antigravity CLI: `/skills
  reload`). Check the folder in the table exists and contains `mk-boss/SKILL.md`.
- **"skip ... (exists)".** The target already exists; use `--force` to replace it.
- **The subagent used the boss's model and saved nothing.** The harness ignored
  the model choice or the ladder names a model your account does not have. Check
  `skills/mk-boss/harness/<name>.md` against your model list.
- **Antigravity/Cursor helpers are not found.** Confirm the files exist in
  `~/.gemini/config/agents/` / `~/.cursor/agents/`.
- **Is it safe?** The scripts only write to the folders above and
  `~/.mk-skills`; skills are plain text. See [SECURITY.md](SECURITY.md).

## Contributing, license

[CONTRIBUTING.md](CONTRIBUTING.md) · [CHANGELOG.md](CHANGELOG.md) · MIT, see [LICENSE](LICENSE).
