# Delegating Implementation to Another Model (Phases 4–5)

Read this when tasks will be implemented by a different model, agent or session
than the one that planned them (e.g. plan on a frontier model, implement on a
cheaper one, from any provider).

## Cost model: sessions are the expensive part

Every fresh implementer session pays a fixed overhead (its own system prompt,
tool definitions, reading the repo) of tens of thousands of tokens before it
writes a line. The task card itself is small. So:

- **One session per slice, not per task.** A slice is everything one person
  would do in one sitting: one module or one group of related ACs, typically
  up to ~300 changed lines. A feature that fits in one slice gets **one**
  session. Never split by layer (db, errors, functions) into separate sessions.
- **Parallel only when slices touch disjoint files** and don't depend on each
  other. Mark them `[P]`.
- The implementer is told *where* things are; it should not need to explore.

## The task card

One file per slice: `specs/NNN-name/tasks/S1.md`. It must stand alone: the
implementer has no memory of planning. Keep it under ~400 words; point to
spec.md for anything longer instead of copying it.

```markdown
# S1: <slice name>        Spec: ../spec.md   Plan: ../plan.md
Goal: <one sentence>
Acceptance criteria: <copy the AC lines this slice covers, verbatim>
Confirmed decisions: <only decisions marked CONFIRMED in spec.md>
Files you may edit: <paths>      Files to read first: <paths>
Interfaces: <exact function/endpoint signatures, error codes, data shapes>
Tests: <command>; write these cases first: <concrete given/when/then values>
Done when: <command> passes and every AC above has a test
Do not: edit other files, commit, or tick tasks — unless stated here
Report: use the implement-task report format
```

**Only confirmed decisions go on a card.** If writing the card forces a choice
the spec doesn't make (units, error codes, which statuses, return shape), that
is a `[NEEDS CLARIFICATION]` for the human, not a "fixed rule" for the
implementer. The implementer will build whatever the card says, mistakes
included.

## Dispatch: pick the first mode that applies

1. **Inside Orca** (`ORCA_CLI_COMMAND` is set, or the `orchestration` skill is
   available): first **commit** spec.md, plan.md and the cards (a new worktree
   is created from git; uncommitted files are not in it). Then start one Orca
   worker per slice with the card as its spec file, the implementer agent and
   model, and `--worktree new-child --name <slice>` for `[P]` slices
   (`--worktree current` for a single slice). Follow the orchestration guide;
   end your turn and let Orca wake you on `worker_done`. Cards for Orca workers
   say "commit on your branch" under Do not.
2. **The agent can start subagents with a chosen model** (e.g. Claude Code,
   OpenCode): start one per slice on the implementer model. Prompt: "Use the
   implement-task skill. Your task card: <path>." Nothing else.
3. **Otherwise:** tell the user, per slice, the exact line to paste into a new
   session on the implementer model: `Use the implement-task skill. Your task card: <path>.`

**Which model:** use the project's `Implementer:` line in AGENTS.md or
CLAUDE.md (e.g. `Implementer: codex / gpt-5-mini`). If there is none, ask the
user once, recommend a tier, and offer to record the answer there:
- **Small, fast tier** (Haiku-class, Flash-class, mini) for cards whose
  decisions are all confirmed, with files listed and test cases given. In
  tests, Haiku 5.5 matched Sonnet 5.5 on every hidden acceptance test at
  ~1/13 of the cost.
- **Mid tier** (Sonnet-class) for slices with UI work, an unfamiliar framework,
  or more than ~300 changed lines.

## After each slice

Read the implementer's report and `git diff --stat`, not the whole repo.
- `STATUS: blocked` → answer from the spec or ask the human; never decide a
  risky question yourself just to unblock.
- Review the diff against the card's ACs and Files list. Send fixes back to
  the same worker/session when the agent allows it, rather than redoing the work.
- Then continue with the Verify phase in tasks-and-verify.md.
