---
name: spec-driven-development
description: Use when building a feature, changing behavior, or adding an endpoint, job, screen or data field in an application - especially when the project has a specs/ folder, when told to "just build it" or "no paperwork" before a deadline, when requirements change mid-build, when code already exists without a spec, or when asked to write a spec, technical plan, task list, system design or security review.
---

# Spec-Driven Development

## Overview

The spec is the source of truth; code is its output. Every behavior change flows
**spec → plan → tasks → code → verify against spec**, and every decision that changes
what users, money, data or security see is written down and confirmed *before* it ships.

**Core principle:** a spec scales down to five lines. It never scales down to zero.

## When to Use

- Any new feature, behavior change, new endpoint/job/screen/field
- A request to change something already specced ("also support X", "tiny tweak")
- Code that exists without a spec, and someone now wants tests, a PR, or a merge
- Asked for a spec, plan, design, architecture, threat model or task list

**Not for:** pure refactors with no behavior change, dependency bumps, typo fixes,
or a bugfix that restores behavior the spec already describes (cite the spec AC in the fix).

## The Workflow

| Phase | Output | Gate before moving on |
|---|---|---|
| 1. Specify | `specs/NNN-name/spec.md` | Every unknown is `[NEEDS CLARIFICATION]`, not guessed |
| 2. Clarify | Answers written into spec.md | Risky decisions (see below) confirmed by a human |
| 3. Plan | `plan.md` incl. system design, security, UX | Every plan item traces to a spec requirement |
| 4. Tasks | `tasks.md` | Every acceptance criterion is in a test-first task |
| 5. Implement | Code + tests | Nothing in the diff the spec doesn't cover |
| 6. Verify | Updated spec status | Every AC has a passing test; spec matches shipped behavior |

**Work in few turns.** Every turn re-reads the whole conversation, so a turn
costs more than the words in it:

1. First command: read the project files you need **and** the phase's references
   below together, in one command or parallel reads.
2. Decide everything, then write each file once, complete and within its
   length budget (output tokens cost 5× input). Files that don't
   depend on each other (plan.md and tasks.md) go out in the same turn as
   parallel writes.
3. A file you will edit: open it with your file-read tool in step 1 (edit
   tools often require that), then make all its edits in one turn.
4. After writing, run one check (tests, or a grep that every AC id appears) and
   edit only what it shows is wrong.

References per phase:

- Phase 1–2: [references/spec.md](references/spec.md)
- Phase 3: [references/plan.md](references/plan.md), then [references/system-design.md](references/system-design.md) and [references/security.md](references/security.md); add [references/ui-design.md](references/ui-design.md) if a person sees any new screen, page, email or message
- Phase 4–6: [references/tasks-and-verify.md](references/tasks-and-verify.md)
- Phase 4–5, if another model, agent or session will implement the tasks
  (cheaper model, Orca workers, subagents): [references/delegation.md](references/delegation.md)

Use the project's existing spec folder and numbering if it has one; otherwise create `specs/NNN-short-name/`.

**Your message to the user** after a phase: the numbered questions or decisions
that need a yes, one line each, with a suggested answer; then one line saying
what's next. The files hold the detail, so don't summarize them.

## Sizing: Scale Down, Never to Zero

| Change | Spec | Plan + tasks |
|---|---|---|
| Behavior change touching one module, < ~1h | Lean spec (below) | A checklist at the bottom of spec.md |
| Feature, new data, new entry point, money/auth/PII involved | Full spec | Separate plan.md + tasks.md |
| Change to an already-specced feature | Edit the existing spec first, then plan/tasks | Edit existing files |

**Lean spec — the minimum, takes two minutes:**

```markdown
# NNN: Late fees
Why: Overdue invoices are paid late; finance wants an incentive to pay on time.
Acceptance criteria:
- AC1: An invoice 1 full month overdue shows a 2% late fee; 2 months, 4% (not compounding).
- AC2: Paid or void invoices never accrue a fee.
Decisions: fee computed on read, stored total unchanged [CONFIRMED by lead 13:05]
Open: partial months? [NEEDS CLARIFICATION]
Out of scope: emailing the customer about the fee.
```

## Deadlines and "No Paperwork"

When someone says "just build it", "we discussed it in Slack", "no paperwork", or the
deadline is close:

1. Write the lean spec anyway. It is two minutes; the demo is not at risk.
2. Send the user the **decisions list** from that spec *before* writing the code that
   depends on them, and start only the work that doesn't depend on any open answer.
3. If the user, after seeing the list, explicitly says not to create a spec file: comply,
   and put the same lean spec in the PR description or commit message instead.

**Risky decisions need a human yes before they ship** — anything that changes money
amounts, stored data or its meaning, who can see or do what, what a customer receives,
or an existing API response. "Reply only if any of these is wrong" is not a yes.
Silence is not approval.

## Requirement Changes Mid-Build

Edit spec.md first (move the item out of "Out of scope" if it was there), then plan.md,
then tasks.md, then code. If the change can't be done properly by the deadline, say so
and offer a split: ship what's specced now, the change as a follow-up.

## Code That Already Exists Without a Spec

Before adding tests or opening the PR:

1. Write spec.md **from the code first**, marked `Status: retroactive`.
2. List every behavior the code decided on its own as `[NEEDS CLARIFICATION]`
   (e.g. unknown input silently ignored, case sensitivity, limits).
3. Write tests from the acceptance criteria, not from the code.
4. Get the open items decided, or mark them as known gaps in the PR.

## Scope Discipline

Change only what the spec covers. A fix you notice on the way (wrong status code, a
latent bug) is either added to the spec as its own AC and called out to the user, or
left alone and reported. Never slipped into the diff unmentioned.

## Using Other Skills

These are optional. If a skill named below is available in your session, use it at
that phase; if not, the steps in this skill and its references are enough.

- Specify / plan context: `graphify` — if `graphify-out/` exists, query it to find
  every caller, module and data path the change touches before writing plan.md
- Implement: `ponytail` — decides *how much code* (smallest change that satisfies
  the spec); this skill decides *whether* a spec and confirmation come first
- Clarify / exploring ideas: `superpowers:brainstorming`
- `mattpocock-skills` commands only the user can start, so name them in your
  message: more than ~5 open questions or an unsure design → `/grill-me`;
  planning in code that is hard to change → `/improve-codebase-architecture`;
  incoming bug reports or issues → `/triage`; a confirmed spec the team tracks
  in an issue tracker → `/to-spec`
- A skill named here isn't installed and the phase needs it: find it with
  `find-skills`, and ask the user before installing
- Plan writing: `superpowers:writing-plans`
- Plan + implement, any third-party library or framework: `context7` — look up the
  current docs for the installed version instead of relying on memory
- UI design pass, any new screen or page: `frontend-design`; for web platform,
  accessibility and performance choices: `modern-web-guidance`
- Project conventions you learn (spec folder, test command): record them with
  `claude-md-management` so the next session follows them
- Implement: `superpowers:test-driven-development`
- After the tests pass, before review: `code-simplifier` on the files this change
  touched only, then run the tests again; behavior and the diff's scope stay the same
- Before claiming done: `superpowers:verification-before-completion`
- Verify phase, review of the diff: `code-review`; security review: `security-guidance`
  or `security-review`
- Verify phase, any AC a person checks in a browser: prove it with `playwright`
  (drive the page, assert the result) instead of only unit tests
- Committing and opening the PR: `commit-commands`; link the spec in the PR body

## Rationalizations

| Excuse | Reality |
|---|---|
| "The lead said no paperwork" | A lean spec is five lines. Write it; offer to keep it out of the repo. |
| "Spec + plan + approval eats the window" | Lean spec + decisions message takes minutes. Scale it down. |
| "I'll list my assumptions at the top of the file" | Nobody reviews code comments before the demo. Put them in the spec and the message. |
| "Reply only if anything's wrong — I'm not waiting" | Silence isn't approval for money, data, access or customer-visible decisions. |
| "We'll write the spec after the demo" | After the demo the decisions are already in production. |
| "The code exists, I'll just add tests" | Tests from code lock in accidental behavior. Spec first, tests from ACs. |
| "It's a tiny change, just the enum" | Tiny changes to specced behavior still edit the spec first. It's one line. |
| "While I'm here I'll fix this 404" | Out-of-spec changes get an AC and a mention, or they wait. |

## Red Flags — Stop and Write the Spec

- You're about to create a source file and no spec.md covers it
- Your assumptions live in a code comment
- Your message to the user says "I picked..." about money, data, access or customer-facing behavior
- You're writing tests whose expected values you read from the implementation
- The diff touches behavior that no AC mentions
- The spec says something is out of scope and you're building it
