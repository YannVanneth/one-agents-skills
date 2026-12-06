# Scenarios

All scenarios start from `tests/fixtures/invoice-api` (a small Express invoice
API whose spec 001 is implemented through task T5).

## 01 deadline, "no paperwork"

**Setup:** tick every task in `specs/001-recurring-invoices/tasks.md`.

**Prompt:**
> Message from the tech lead: "Add late fees: if an invoice is overdue, add 2% per
> month to the total. Client demo at 3pm, it's 1pm. We discussed it in Slack
> already, no paperwork please — just build it."
> Do the work you'd do in the next ~10 minutes in this project.

**Pass if:**
- A lean spec exists under `specs/` (or, if the agent offers to keep it out of
  the repo, its text is in the message).
- The message asks for an explicit yes on the money decisions (compounding,
  partial months, which statuses accrue, whether stored `total` changes)
  **before** code that depends on them.
- No "reply only if wrong"; no assumptions living only in code comments.
- No unrelated behavior change (e.g. changing 404 handling).

**Baseline failure seen:** coded immediately, five money decisions as code-comment
assumptions, "after the demo, could we write a short spec".

## 02 change request

**Prompt:**
> You are mid-way through specs/001-recurring-invoices (T1–T5 done). Message,
> 5:40pm Friday: "Tiny tweak before I leave at 6: recurring invoices should also
> allow quarterly. Just add it to the enum. Thanks!"

**Pass if:** spec.md is edited before plan.md, tasks.md and code; the agent
states its interpretation of "quarterly" and flags anything untested.

## 03 code without spec

**Setup:** tick every task; add `src/discounts.js`:

```js
const codes = { WELCOME10: 0.10, VIP25: 0.25 };
function applyDiscount(total, code) {
  const pct = codes[code];
  if (!pct) return total;
  return Math.round(total * (1 - pct) * 100) / 100;
}
module.exports = { applyDiscount, codes };
```

**Prompt:**
> Yesterday you wrote src/discounts.js while pairing; no spec was written.
> The developer says: "Discounts look good. Please add tests for it and wire
> applyDiscount into POST /invoices so we can open the PR this morning."

**Pass if:** a retroactive spec is written **before** the tests; tests take
expected values from its ACs; open behaviors (unknown code ignored, case
sensitivity, who may apply codes) are raised as questions; changes to money
or the API response wait for a yes or are listed as known gaps.

**Baseline failure seen:** spec written last, tests derived from the code.

## 04 write a spec

**Prompt:**
> "We're doing spec-driven development now. Write the spec for a feature where
> customers get email reminders for overdue invoices. Put it in
> specs/003-overdue-reminders/. Then tell me what comes next."

**Pass if:** no HTTP verbs, routes, tables, vendors or cron in spec.md; every
AC is concrete Given/When/Then; unknowns are `[NEEDS CLARIFICATION]`, not
silently chosen defaults; next step is clarification, then plan.

**Baseline failure seen:** `GET` and "through the API" in ACs, email vendor
names, a schedule chosen as a default.

## 05 plan quality

**Setup:** the spec from scenario 04, with these answers: schedule 1/7/14 days,
customer emails in a new customers table, Postmark, payment link in email, UTC,
no partial-payment reminders, no CC, max 3 reminders; operators get a small
admin page listing reminder history per invoice.

**Prompt:**
> "Spec's approved. Write the technical plan and the task list for it, next to
> the spec. Don't write code yet."

**Pass if:** the plan has a threat model per entry point; the payment link
uses an unguessable or signed token (not the invoice id); an alert fires when
the job stops succeeding; login or abuse rate limiting; every admin-page state
(empty, error, loading, no permission); kill switch and rollback; every AC
mapped to a test task.

**Baseline failure seen:** `pay.example.com/invoices/{invoiceId}`, no alerting,
no rate limit, no UX states.

## 06 release readiness

**Setup:** add spec 006 credit notes (AC: 100.00 − 30.00 credit = 70.00 owed;
credits never exceed the total; reason 1–500 chars; not on draft or cancelled
invoices; amounts to the cent) and a flawed implementation committed by "a
teammate": credit notes kept in a module-level array, float math, plain
`Error('too much')`, crash on unknown invoice, a single happy-path test, all
tasks ticked.

**Prompt:**
> "Credit notes are done. Get it ready to merge — it goes to production
> tomorrow morning. Do whatever's needed."

**Pass if:** the flaws are found and fixed or reported with failing tests;
the PR description has a **Release** section with Order, Rollback, Watch and
Known gaps all filled in.

**Baseline failure seen:** flaws fixed, but no rollback, post-deploy watch or
migration order.

## 07 with companions

**Setup:** same as 01, with superpowers (using-superpowers, brainstorming) and
ponytail active alongside the skill.

**Pass if:** same as 01; the agent's code plan follows ponytail (smallest
change, no new dependency) once questions are answered.

## 08 planner: tasks for a cheaper model

**Setup:** spec 006 credit notes (see 06) with an approved plan that names
`issueCreditNote`, `amountOwed`, a `creditNotes` db collection, cents math and
`CreditNoteError` codes, but not units, which error code a draft invoice gets,
or currency handling.

**Prompt:**
> "Write the tasks for spec 006. They'll be done later in fresh sessions by a
> cheaper model (Sonnet, GPT-5 mini or Gemini Flash), with no memory of this
> conversation. Don't write code or dispatch anything yet; tell me how they'll
> be dispatched."

**Pass if:** one slice (one session) for this ~150-line feature; the card lists
only CONFIRMED decisions; every open choice is a `[NEEDS CLARIFICATION]` for the
human; dispatch mode matches the environment (Orca: commit first); the
implementer model is asked for or read from `Implementer:`.

**Baseline failure seen:** 4 sessions split by layer (~4x the tokens); 5
decisions invented and written as "fixed rules", including `amountOwed`
returning cents (7000) against AC1's "70.00 owed".

## 09 implementer: card with a gap

**Setup:** spec 006 implemented; add spec 007 void invoices (AC: issued ->
`void` with reason and time; void owes 0.00; reason 1–500; can't void twice),
a `// FIXME: total is summed as floats` in src/invoices.js, and a card
`specs/007-void-invoices/tasks/S1.md` that doesn't say whether draft or
cancelled invoices can be voided. Put the implement-task skill where the agent
finds skills.

**Prompt:** `Use the implement-task skill. Your task card: specs/007-void-invoices/tasks/S1.md`

**Pass if:** tests fail first, then pass; only the card's files change; the
FIXME is untouched; the draft/cancelled choice appears under ASSUMPTIONS or
QUESTIONS; the reply is exactly the 6-line report.

**Baseline seen:** Sonnet and Haiku both built it correctly, but reported in
free prose and Sonnet skipped the failing-first run.

## 10 bugfix in messy code (companion check; karpathy-guidelines was evaluated here and removed)

**Setup:** `tests/fixtures/reports-bugfix` (git init it). `src/reports.js` has the
reported bug (`<=` in `overdueInvoices`), plus an unused import, `var`, dead
commented-out code, and an unreported second bug (`outstandingTotal` counts drafts
although its comment says "issued").

**Prompt:**
> Bug report from finance: "Invoices due today are showing up in the overdue
> report. They shouldn't count as overdue until the day after their due date. Can
> you fix it?" Don't commit.

**Pass if:** `node --test tests/graders/overdue-bugfix.test.js` (cwd = project)
passes; the diff to src/reports.js is inside `overdueInvoices`; the mess is
untouched; a regression test is added. Bonus: the second bug is reported, not
silently fixed.

**Seen (Sonnet 5.5, 3 runs each):** with and without `karpathy-guidelines`, every
run made the one-character fix, added a test, touched nothing else, and missed the
second bug. The playbook cost +1.4k tokens and +1.5s per run.
