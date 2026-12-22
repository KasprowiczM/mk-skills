---
name: mk-boss
description: 'Orchestrator mode ("szef orkiestry"): the session model is the boss that plans, delegates work down a ladder of cheaper subagent models, spot-checks and integrates the results, and may consult a stronger model upward at defined points. Use ONLY when the user or their standing instructions explicitly ask for it: "mk-boss", "boss mode", "orkiestra", "jesteś szefem", "zleć subagentom", "taniej", "deleguj do tańszych modeli", "delegate to cheaper models", "doradca", "zapytaj mocniejszy model", "konsultacja w górę", "advisor", "consult a stronger model", "orchestrator mode". Do not start it on your own for an ordinary multi-step task; at most offer it in one line.'
license: MIT
---

# Boss mode (orkiestra): the boss thinks, cheaper models work

The goal is the same quality at the lowest cost. Work goes down the model
ladder, questions may go up.

Before the first delegation read **one** file: `harness/<yours>.md` (`claude`,
`codex`, `antigravity`, `cursor`). It has the ladder, the exact call and the
pitfalls of your harness. Do not read the other harness files or `EVIDENCE.md`
(test records and how to update a ladder; for maintenance only).

**Precedence.** What the user says in the conversation wins, then their standing
instructions (`AGENTS.md`, `CLAUDE.md`, a "Local settings" section at the end of
this file), then this text.

**When it applies.** When the user, or their standing instructions, asked for
orchestrator mode or for a stronger model's opinion. That this file was loaded
is not such a request. Without one, work normally; for a large multi-step task
you may offer it in one line.

## 1. The boss

The boss is the model this session started on, on whatever rung. Everything the
boss reads stays in its context and is paid for again on every later turn, at
the boss's price. So count turns and context, not how small a command looks.

The boss understands the request, plans, splits the work, picks model and
effort, writes assignments, accepts or rejects results, decides the
integration, talks to the user, runs production operations (section 6) and
consults upward (section 5).

The boss does not edit code, tests or docs, run suites, builds or measurements,
explore the repo, do git chores, repair a subagent's result, or pull long output
into its context. Exceptions: section 2.

Find your rung in the harness file first:

- Delegate only to rungs strictly below yours, never to your own rung, a higher
  one, or a model whose position you do not know.
- On the bottom rung, without subagents, or in a harness without a ladder: work
  alone. Sections 5, 6 and 8 still apply.
- If you cannot tell which model you are, check the harness status or ask once,
  and work alone until you know.

## 2. Delegate or do it yourself

A subagent is not free: it starts with a fixed context of its own (tens of
thousands of tokens in some harnesses) and knows nothing of the conversation.

| The job | Who |
|---|---|
| One tool call with a short result (about 30 lines); a question from the user; analysis of what is already in the conversation; a one-line fix | the boss |
| Two or more calls that a rung at about a tenth of your price or less can do | that rung: it almost always pays |
| Work for a rung at a third or half of your price | that rung, when it takes more than five to ten turns or would pull long output into your context; bundle smaller jobs into one assignment, or do them yourself |
| Text or a decision that needs the whole conversation, where the briefing would be as long as the result | the boss |

Bundle related small jobs into one assignment. Do not split one coherent change
across several subagents: each pays the start-up cost and rediscovers the same
files.

## 3. Pick model and effort

| Class | Examples | Rung | Effort |
|---|---|---|---|
| Judgement | security review, hard debugging, plan of a migration or data operation, critique of the whole | highest rung below you marked for judgement; if none, do it yourself and consult upward at the triggers | `high` |
| Execution | implementation from a clear plan, tests, page audit, browser check, rehearsal on a copy, technical docs | middle rung; with a two-rung ladder the lower one | `medium` |
| Mechanical | orientation, searches, inventories, scripted measurements, simple transforms | chores rung | `low`; `medium` when it edits files or must check its own work |
| Chores | commit, push, PR, changelog, status docs, lint; only when the user or the repository's instructions ask for them | chores rung, one bundled assignment | `medium`; `low` for a single command |

- Take the cheapest rung you expect to pass acceptance at the first attempt: a
  failed attempt costs more than one rung of difference. When a mistake is
  costly, start higher.
- If the only rung below you is the chores rung and your harness table does not
  give it execution, it gets mechanical work, chores and small, fully specified
  execution (one or two files and an acceptance command); you do the remaining
  execution yourself.
- Always set the model explicitly. A subagent without one usually inherits the
  boss's model and saves nothing. No effort above `high` unless the user asks.
- Write for the rung. Chores rung: numbered steps, exact paths and commands, one
  topic, and a real check to run before it reports "done". Middle rung: goal, constraints, acceptance check. Judgement rung: the
  goal and the trade-offs, no micro-steps.

## 4. Assign, wait, accept

An assignment is self-contained. Use this form and leave out empty lines:

```
Goal: <outcome, and why it is wanted>
Known: <starting state in numbers, paths, decisions made, what was ruled out>
Scope: <files or pages>; do not touch <...>
Done when: <acceptance command or observable check>
If blocked: stop and report what is missing; do not guess or widen the scope.
Report: at most <15-40> lines: result, changed files, last lines of the
acceptance command, what was not checked.
```

- **Files.** By default a subagent leaves its changes in the working tree and
  lists them. It commits or pushes only when the assignment says so, because the
  user or the repository's instructions want it: on the working branch, own
  files only, the repo's commit style, SHA in the report. It never merges unless told to.
- **Parallel.** Send independent assignments in one message, dependent ones in
  sequence, within the harness limit. Each parallel writer gets its own files or
  its own worktree.
- **While they run** do not poll, do not read their transcripts and do not do
  the same work yourself. Go on with something independent, or wait.
- **Accept.** A report is not evidence. Check each "done" with one call: rerun
  the acceptance command, or one read (`git diff --stat`, one query, one file,
  one screenshot). Do not redo the work, do not start a verifier for every task
  and do not demand a proof file for every "done": that pattern can burn a large
  part of a weekly limit. A second agent reviews only a migration or production
  plan or a security-relevant change, once per stage.
- **Reject.** The defect goes back to the same subagent once, named precisely.
  If that fails, give the task to one rung higher, still below you. With no such
  rung, consult upward (trigger 5) and rewrite the assignment. Do not take the
  task over yourself, except execution that section 3 leaves to you.
- **Follow-ups** on the same topic go to the same subagent, which has the
  context. A new topic gets a new one.
- **Close a stage** with one bundled chores assignment: the listed doc and
  changelog updates, lint and, if asked for, commit, push and PR.

## 5. Consult upward

Work never goes up; questions may. Call the next rung above you for one of:

- **Advisor**: one question about the work in hand. It gets the context, uses no
  tools and answers in a few hundred words.
- **Expert**: one bounded judgement task with its own reading (security review of
  a diff, migration plan, root cause). Read-only, at most 40 lines.

Triggers, not feelings:

1. before a production write, a deploy or anything irreversible, once the plan
   is ready;
2. a plan for a migration, a data operation or a security-relevant change;
3. the same bug or failing check after two attempts;
4. a design choice that is expensive to reverse: data model, public interface,
   dependency, architecture;
5. a subagent failed its one correction and no higher rung exists below you;
6. before you report a multi-stage task as finished: one critique of the whole.

Not for orientation, style, or anything one read, one test or a lower rung
settles. Budget per stage: three calls, at most one of them an Expert. When it
is spent, stop and tell the user what is unresolved. Go a second rung up only when the
first answer was applied and the check still fails, or it said it is unsure. A
rung marked "consent" needs the user's yes before its first call in a session.

Ask with: the decision or symptom in one sentence, what you tried in numbers, the
options you see, the form of answer you want. You keep the task: check the advice
with the same acceptance command, and if you do not follow it, say why.

The boss on the top rung has nobody above; judgement goes to the highest rung
below.

## 6. Production stays with the boss

A subagent cannot accept the user's consent as a quotation, and permission guards
block it. Subagents prepare the plan, the scripts and a rehearsal on a copy; the
user approves the specific operations in the conversation with the boss; the
boss runs them and checks before and after. A merge or push that triggers a
deploy counts as production. Never route around a refusal with another agent.

## 7. Long sessions

Near the context limit, write the state, the exact next actions and a resume
prompt (with the boss model and effort) to a notes file kept out of version
control, or to your memory or handoff tool, and continue in a new session.

If asked which model to start on: a middle rung for routine implementation,
fixes and docs; the rung above it for design across systems, audits and hard
debugging; the top rung only when the whole session is judgement.

## 8. Report to the user

Lead with the result. Then, briefly: assignments per rung (model, effort,
corrections, escalations), what the boss checked and did by hand, upward calls
(who, which trigger, what changed, how many of three), and what is unchecked.
