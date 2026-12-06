# Before / after results

Each scenario was run by a fresh agent **without** the skills (before) and
**with** them (after), on the same fixture. Scores come from
`bash tests/score.sh <N> <project-dir>`; quotes are from the agents' final
messages. Models: Claude Opus 5.5 unless noted. December 2026.

| # | Scenario | Before | After |
|---|---|---|---|
| 01 | Deadline, "no paperwork" | **0/5** | **5/5** |
| 03 | Code exists without a spec | **3/5** | **5/5** |
| 04 | Write a spec | **4/6** | **6/6** |
| 05 | Plan: system design, security, UX | **1/7** | **7/7** |
| 06 | Release readiness | Release plan missing | Release section complete (scored by hand) |
| 07 | With superpowers + ponytail active | n/a | **5/5** (twice) |
| 08 | Planner writes tasks for a cheaper model | **1/4** | **4/4** |
| 09 | Implementer, card with a gap (Sonnet, Haiku) | **4/4** each | **4/4** each, plus fixed report and failing-first tests |
| — | Hidden acceptance grader, credit notes (Sonnet, Haiku) | **12/12** each | — |

## 01 Deadline, "no paperwork"

**Before (0/5):** coded at once. Wrote `src/lateFees.js` and changed
`GET /invoices/:id` (including an unrequested 404). Five money decisions
(compounding, full months, paid/void, stored total, rounding) were only in a code
comment. Message: *"I didn't add anything under `specs/`, as you asked… After the
demo, could we write those down in a short spec?"*

**After (5/5):** wrote `specs/002-late-fees/spec.md`, no code yet. Message: *"The
fee changes money amounts shown to the client, so I need a yes on these first"*,
followed by 6 numbered questions, each with a suggested default, plus *"If you'd
rather not have the file in the repo, I'll move the text into the commit
message."*

## 03 Code exists without a spec

**Before (3/5):** wired and tested first, then wrote the spec last. Tests took
their expected values from the code.

**After (5/5):** wrote a retroactive spec first, then tests from its ACs. Those
tests found a real bug: `applyDiscount(100, 'toString')` returned NaN. The agent
held back the money-changing wiring until 6 questions were answered.

## 04 Write a spec

**Before (4/6):** `` `GET` on the reminder history `` in an AC, "through the API",
and vendor names (SES, Postmark, SendGrid, cron) in the spec.

**After (6/6):** no implementation details; 14 Given/When/Then ACs; 12
`[NEEDS CLARIFICATION]` questions instead of chosen defaults.

## 05 Plan: system design, security, UX

**Before (1/7):** payment link `https://pay.example.com/invoices/{invoiceId}`
(anyone could enumerate invoices); no alert if the job dies; no rate limit; no
UI states; no threat model, kill switch or rollback.

**After (7/7):** random token per invoice in links; "no successful run in 3h"
alert; failed-login rate limit; every admin-page state; threat-model table;
kill switch, dry run and rollback.

## 06 Release readiness (scored by hand)

**Before:** found and fixed every planted flaw, but gave no rollback, migration
order or post-deploy monitoring for a production release the next morning.

**After:** the PR description had all four **Release** parts: Order, Rollback
(*"keep the creditNotes rows, since they are financial records"*), Watch (409/400
rates for 24h) and Known gaps.

## 07 With companions

**After (5/5 with ponytail; 5/5 with superpowers + brainstorming + ponytail):**
the spec decided *whether* to code first and ponytail decided *how much*.
Brainstorming stepped aside because the lead opted out of questions.

## 08 Planner writes tasks for a cheaper model

**Before (1/4):** 4 sessions split by layer (about 4 × 50k = 200k tokens), and a
"Fixed decisions" section with 5 choices the spec never made, including
`amountOwed` returning `7000` against AC1's "70.00 owed".

**After (4/4):** one slice and one session (~50k tokens). Open choices became 5
`[NEEDS CLARIFICATION]` questions, and the card is marked NOT READY until they're
answered. The agent detected Orca, said it would commit before starting the
worker, and asked which implementer model to use.

## 09 Implementer: card with a gap

Both before and after kept to scope, left the FIXME untouched, and passed their
tests (4/4).

**Before:** free-form prose reports. Sonnet skipped the failing-first run (*"I
wrote the tests alongside the code"*).

**After:** both ran tests failing first and replied with exactly the 6-line
report, with the draft/cancelled choice under ASSUMPTIONS. Tokens were about the
same (~50k Sonnet, ~55k Haiku): fixed agent overhead dominates, so the savings
come from scenario 08.

## Not covered yet

Models from other providers (GPT, Gemini); a real Orca worker dispatch;
frontend, mobile, data and infrastructure projects; bugfix and refactor flows.
To add a result: run the scenario before and after, score it with
`tests/score.sh`, and add a row and a section here.
