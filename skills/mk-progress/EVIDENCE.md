# Evidence

Not needed while working. It records where each claim in `harness/*.md` comes
from. Checked 2026-12-27.

"Binary" means a string found in the installed program. It shows the text exists,
not that the feature is on.

## Live test, 2026-12-27

One run per harness, prompt: a 3-step read-only task that named the skill.

| Harness and call | Seen |
|---|---|
| Codex 0.179.0, `codex exec --json --sandbox read-only` | The skill and `harness/codex.md` were read. No `update_plan` call or plan event (no `[tools.update_plan]` in the config). The text fallback was printed and ended `Tasks 3/3 · All steps done`. A `- [ ]` checklist was printed before the skill was read, from the rules-file snippet alone. |
| agy 1.6.2, `agy -p --sandbox --output-format stream-json` | The skill was read. `update_steps` was called 3 times, first with `{"steps":[{"status":"in_progress","title":...},{"status":"pending","title":...},...]}`, returned "OK", final all `done`. The last step was never shown `in_progress`. |
| cursor-agent 2.0.25 (Grok Build), `-p --sandbox read-only --permission-mode default` | `todo_write` was called 4 times, first `{"merge":false,"todos":[{"id":"1","content":...,"status":"in_progress"},...]}`, later `merge:true` by id, final all `completed`. The project copy in `.agents/skills` was not discovered: the project was not trusted ("Project trusted: no"). |

The texts of the skill and harness files were revised after these runs. Claude
Code was not run.

## Rules-file tests, 2026-12-27, after 0.9.0

One run each, on a trivial task, in a scratch project with three small text
files. The prompt did not name the skill: "Do these in order: 1) list the files
here, 2) count the lines in each .txt file, 3) tell me which file is longest."

### A. Codex CLI 0.179.0

```
codex exec --json --sandbox read-only --ephemeral -c tools.update_plan.enabled=true "<prompt>"
codex exec --json --sandbox read-only --ephemeral "<prompt>"   # [tools.update_plan] enabled = true in the config file
```

- Both ways of setting the switch gave a `todo_list` item (`item.started`, three
  `item.updated`, `item.completed`) with `items` of `{text, completed}`. It was
  made before the first command and ended with all three steps completed.
- The earlier run without the switch (first table) had no plan event and printed
  the text fallback.
- With a rules-file line in place the agent also read the installed `SKILL.md`
  and `harness/codex.md` unprompted.

### B. Grok Build CLI (`cursor-agent` 2.0.25)

```
cursor-agent -p --sandbox read-only --permission-mode default --no-memory --output-format streaming-json "<prompt>"
```

The always-on rule was in a file under `~/.grok/rules/`; `grok inspect` lists
such a file as a global instruction. The todo tool's schema is loaded on demand:
`search_tool` first, then `todo_write`. Three wordings, one run each:

| Wording of the rule | Seen |
|---|---|
| 1. Load the skill at the start of any task with two or more steps and use the native checklist tool; without one, print the checklist and a status line per step (close to the 0.9.0 snippet) | The task was judged too simple; no list at all |
| 2. Adds: make the list first, before other tools; skip it only for a one-line answer with no tool calls; a task that looks simple still gets the list | Text checklist only (`○ ○ ○`, then `✓ ✓ ✓`); the call that loads the tool schema was avoided |
| 3. Adds: use the native checklist tool, also when its schema must be loaded first; only a harness without one prints the checklist | `search_tool`, then `todo_write` three times: step 1 `in_progress`; step 1 `completed` and step 2 `in_progress`; all three `completed`. The tool result has a `TodosUpdated` summary with these words |

Codex was run again with wording 3: the list was made before the commands and
ended with all steps completed.

The snippet published in 0.9.0 is superseded by the three lines in `SKILL.md`,
which follow wording 3.

## Claude Code 2.1.355

| Claim | Source |
|---|---|
| Task tools and `TodoWrite` default only on older models, from v2.1.268; background and cloud sessions have them on every model; `CLAUDE_CODE_ENABLE_TODO_TOOLS=1`, `CLAUDE_CODE_ENABLE_TASKS=0` | https://code.claude.com/docs/en/tools-reference ("Task tool availability"); both variable names also in the binary |
| `TaskCreate` subject, `TaskUpdate` status and delete | tools reference and binary tool text; the word `deleted` and field names not read from a live schema |
| `plan` tool shape | `plugins/mk-progress/hooks/register.tsx` |
| `mcp__ccd_turn__update_plan` with `advance`, `done`, `start` | `plugins/mk-progress/hooks/register.tsx` lines 929-950; unverified against the app |

## Codex 0.179.0

| Claim | Source |
|---|---|
| `update_plan`, `explanation`, step and status, one `in_progress`, refused in Plan mode | binary |
| Status words `pending`, `in_progress`, `completed` | binary (prompt text) |
| Config key `tools.update_plan.enabled` | binary; confirmed by live run A, with `-c` and in the config file |
| Status-line item `task-progress` | binary |
| Off by default in 0.179.0 | confirmed: no plan event in the run without the switch, `todo_list` items in the runs with it |
| `codex exec --json` shows the plan as `todo_list` with `text` and `completed` | live run A |
| The default changed in 0.152.0 | unverified: third-party reports, for example https://codex.danielvaughan.com/2026/09/03/codex-cli-v0152-vim-search-mcp-per-tool-token-limits-planning-tool-opt-in/ |
| How the desktop app shows the plan, `/statusline` as the way to add the item | unverified |

## Antigravity (agy 1.6.2; 1.6.4 installed at the later check)

| Claim | Source |
|---|---|
| `update_steps`, `{steps: [{title, status}]}`, at most 12 steps, each call replaces the list | binary (tool schema and text); shape also in the live run |
| For 3 to 12 steps, skipped for 1-2; several `in_progress` for parallel work; first call together with the first tool call | binary (tool text) |
| Statuses `pending`, `in_progress`, `done`, `skipped`, `failed` | binary (tool text and the invalid-status error) |
| `N/M steps`, checklist of up to seven steps, hides when finished | binary (built-in changelog); not seen on screen |
| Omitted in subagents and side questions branched from them by default | binary (changelog text) |
| IDE behaviour | unverified |

## Cursor (cursor-agent 2.0.25, the Grok Build program)

| Claim | Source |
|---|---|
| `todo_write` and `TodoWrite` names; `merge`, `todos` with `id` | binary; `todo_write` also in the live run |
| `content` field; statuses `pending`, `in_progress`, `completed`, `cancelled` | binary (`TodoStatus` next to `TodoWriteInput`) |
| The tool text asks for a list from three steps | binary (tool text) |
| Grok Build loads the todo tool's schema on demand (`search_tool` first) | live run B |
| The CLI takes global rules from `~/.grok/rules/*.md` | live run B, `grok inspect` |
| `Ctrl+T` toggles the todos pane | binary (built-in help); not seen on screen |
| Project skills load only in a trusted project | live run |
| Cursor IDE, and Cursor's own `cursor-agent` without Grok | unverified |

## Desktop and IDE surfaces (2026-12-27, bundles and docs, nothing opened)

None of these surfaces has had a live run.

| Claim | Status |
|---|---|
| ChatGPT desktop app 26.1218.51550 bundles codex 0.180.0-alpha.5.1 with `update_plan`; the app code handles `turn/plan/updated` | confirmed (bundle) |
| The app picks skills with `@` or loads them automatically | confirmed (docs) |
| The app reads `~/.agents/skills`, shares `~/.codex/config.toml` and `tools.update_plan.enabled`; where it draws the plan | unverified |
| `update_plan` is refused in Plan mode | confirmed (binary text) |
| Plain ChatGPT chats have no local skill folders or plan tool | unverified |
| Codex IDE extension (VS Code build with codex 0.174.0-alpha.17; a build inside the Antigravity IDE with 0.180.0-alpha.5.1) has `update_plan` and the plan-updated handler | confirmed (bundle) |
| The extension shares the CLI's config layers; `$name`, `/skills` or automatic | confirmed (docs) |
| Its default tool state and display | unverified |
| Grok Build desktop 3.36.4 is the Cursor IDE renamed 2026-11-30 (bundle name "Cursor", data folder `.cursor`); Agents Window is a view inside it; the classic IDE remains | confirmed (bundle) |
| It bundles its own agent host; same behaviour as CLI host 2.0.25 | unverified |
| Desktop skill folders `~/.agents/skills`, `~/.cursor/skills`, project `.agents/skills` and `.cursor/skills`, also `.claude` and `.codex`; `/` menu or automatic | confirmed (docs) |
| Terminal UI skill folders `~/.grok/skills`, `~/.agents/skills`, `./.grok/skills` | confirmed (docs) |
| Desktop picks `TodoWrite` or `todo_write` by model | confirmed (app code) |
| "To-dos" card with "N of M Done" | confirmed (strings); placement and default state not seen |
| Plan mode makes an editable plan with its own to-dos | interaction with the tool unverified |
| Rules `.cursor/rules/*.mdc`, `AGENTS.md`, User Rules | confirmed (docs) |
| Antigravity IDE 2.10.0 extension runs the same `agy` program in hub mode (file identical to the CLI) | confirmed (extension code) |
| IDE skills `.agents/skills`, `~/.gemini/config/skills`; `~/.agents/skills` not listed | confirmed (docs) |
| `update_steps` in the IDE's engine | confirmed; whether hub mode offers it and where it shows: unverified |
| Antigravity desktop app 2.43.1 has its own `language_server`; shares `~/.gemini/config` | confirmed (bundle) |
| Desktop skills `.agents/skills`, `~/.gemini/config/skills`, `~/.agents/skills`; `/skill-name` or automatic | confirmed (docs) |
| `update_steps` source is compiled into its server | confirmed; whether offered and shown: unverified |
| Its prompts call a `task.md` artifact the user-facing to-do list | confirmed (strings); current use unverified |
| "N/M steps" line | documented for the CLI only |
| `/plan` makes an implementation-plan artifact, not a checklist | unverified |
| Rules `AGENTS.md`, `GEMINI.md`, `.agents/rules`, also under `~/.gemini/config/` | confirmed (docs) |

## Skill folders

`install.sh` and `docs/harnesses.md` in this repository.

## How to re-check

1. Note the versions: `claude --version`, `codex --version`, `agy --version`,
   `cursor-agent --version`.
2. Search the installed program for the tool name and status words, for example
   `strings "$(command -v agy)" | grep update_steps`.
3. Read the vendor's tool reference.
4. The real test: in a new session ask for a three-step task and look at the
   screen. Add it under "Live test" and replace "unverified".
