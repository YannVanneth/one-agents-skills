# Writing the Spec (Phases 1–2)

A spec says **what** the system does and **why**, in words a product owner can approve.
It contains no **how**: no HTTP verbs, routes, table names, libraries, vendors, queues,
or cron. Those belong in plan.md.

| Spec says (what) | Plan says (how) |
|---|---|
| An operator can see every reminder sent for an invoice | `GET /invoices/:id/reminders` |
| Reminders are sent by email | Postmark, `POSTMARK_SERVER_TOKEN` |
| The check runs at least daily | cron `0 * * * *` running `run.js` |
| A reminder is never sent twice for the same step | unique index on `(invoice_id, step)` |

## Shape

One line per requirement, AC, decision and question. Leave out Users and User
stories when the ACs already say who does what. A full spec is typically
300–700 words; the lean spec in SKILL.md is enough for small changes.

## Template

```markdown
# Spec NNN: <feature name>

- Status: Draft | Clarified | Approved | Implemented | Retroactive
- Owner: <who approves>
- Date: YYYY-MM-DD

## Why
<problem, who has it, what changes for them when this ships — 2–4 sentences>

## Users
- <role>: <what they need from this feature>

## User stories
1. As a <role>, I can <action> so that <outcome>.

## Requirements
- FR-1: <observable behavior, one per line>
- NFR-1: <performance, privacy, availability, accessibility expectation>

## Acceptance criteria
- AC1: Given <state>, when <event>, then <observable result>.
  (Concrete values: dates, amounts, counts. Each AC must be testable as written.)

## Test design
- Boundaries: <each limit: just below, on, just above> → AC…
- Input classes: <each valid kind; each invalid kind rejected> → AC…
- States: <each allowed change; one forbidden change per state> → AC…
- Rule combinations: <one per row of the condition table> → AC…
- Failures: <timeout, retry/duplicate, partial failure, two at once> → AC…
- Who may not: <each role or owner refused> → AC…

## Decisions
- <decision> [CONFIRMED by <who>, <when>] | [PROPOSED — awaiting <who>]

## Out of scope
- <explicitly not doing, so nobody builds it by accident>

## Needs clarification
1. [NEEDS CLARIFICATION] <question> — blocks: FR-n / ACn
```

## Rules

- **Unknowns are questions, not defaults.** If you don't know, write
  `[NEEDS CLARIFICATION]`. You may suggest an answer in the question
  ("suggest: 1/7/14 days?"), but the requirement does not pick it.
- **Every requirement has at least one AC; every AC has concrete values.**
  "Reports can be exported" is not testable; "Given 3 paid invoices in March,
  exporting March gives a file with 3 rows and a total of 450.00" is.
- **Test design names the AC ids for every line**, or says `none` when the
  feature has no such thing. Each limit (a date, amount, count, length) gets
  three ACs: just below, exactly on, just above, e.g. due yesterday / due today
  / not yet due. Input classes include empty, `null`, a number for a string,
  odd keys (`'toString'`), month end, time zones, zero and max. A line with no
  AC is a missing AC: add it, or a `[NEEDS CLARIFICATION]` if the rule is unknown.
- **Out of scope is mandatory.** Name at least the two most tempting extensions.
- **Status moves forward only when its gate holds:** Clarified = no open
  `[NEEDS CLARIFICATION]` blocks an AC; Approved = an owner said yes.

## Clarifying (Phase 2)

- Batch all questions into one message, numbered, most blocking first, each answerable
  in one line.
- Write answers into the spec with one batch of edits: a line each in Decisions,
  and the affected FR/AC lines changed in place. Never rewrite the whole file.
- Gaps found later (while planning) go in as one `[NEEDS CLARIFICATION]` line
  each; they become FRs and ACs once answered.
  Never leave answers only in chat.
- While waiting, you may do work that no open question affects (reading code, test
  scaffolding). Do not build anything an open question could change.
