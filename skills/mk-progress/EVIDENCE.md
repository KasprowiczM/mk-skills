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

The texts of the skill and harness files were revised after these runs; the
revised texts were not run. Claude Code was not run.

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
| Config key `tools.update_plan.enabled` | binary |
| Status-line item `task-progress` | binary |
| Off by default since 0.152.0 | unverified: third-party reports, for example https://codex.danielvaughan.com/2026/09/03/codex-cli-v0152-vim-search-mcp-per-tool-token-limits-planning-tool-opt-in/ ; the live run without the switch made no call, which agrees |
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
