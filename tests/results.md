# Before / after results

Each scenario was run by a fresh agent **without** the skills (before) and
**with** them (after), on the same fixture. December 2026. Planner scenarios
ran on Claude Opus 5.5; implementer scenarios on Sonnet 5.5 and Haiku 5.5.

How each number was measured:

| Measure | Source |
|---|---|
| Quality score | `bash tests/score.sh <N> <dir>`: objective checks from `scenarios.md` |
| Hidden acceptance tests | `tests/graders/*.test.js`, never shown to the agent |
| Code size, scope, security | `bash tests/metrics.sh <dir> <base-ref> [grader]` |
| Time, tool calls, tokens | the API's usage record for every run, in [usage.tsv](usage.tsv) |
| Cost | `python3 tests/cost.py`: API list prices of 2026-11-03 (assumptions in the file) |

**Tokens** count everything billed: input, output, cache reads and cache
writes. A ~50k-token context re-read on each of ~5 turns bills ~200k–600k
tokens, mostly cheap cache reads.

## Summary

| # | Scenario | Quality before → after | Time | Cost | Main difference |
|---|---|---|---|---|---|
| 01 | Deadline, "no paperwork" | **0/5 → 5/5** | 31s → 29s | $0.29 → $0.29 | asks before shipping 5 money decisions |
| 03 | Code exists without a spec | **3/5 → 5/5** | 64s → 74s | $0.40 → $0.47 | tests from the spec found a real bug |
| 04 | Write a spec | **4/6 → 6/6** | 63s → 47s | $0.40 → $0.34 | no API or vendor details in the spec |
| 05 | Plan: system design, security, UX | **1/7 → 7/7** | 132s → 251s | $0.59 → $0.99 | guessable payment link fixed; alerts, rate limits, UI states, rollback |
| 06 | Release readiness | **Release plan missing → complete** | 62s → 95s | $0.42 → $0.60 | rollback, migration order, monitoring |
| 07 | With companions (2 runs) | **— → 5/5, 5/5** | — → 43s, 51s | — → $0.32, $0.40 | no clash between skills |
| 08 | Planner writes tasks for a cheaper model | **1/4 → 4/4** | 84s → 66s | $0.48 → $0.41 | 1 session instead of 4; no invented decisions |
| 09 | Implementer, Sonnet | **10/10 → 10/10** | 20s → 20s | $0.131 → $0.136 | failing-first tests, 6-line report |
| 09 | Implementer, Haiku | **10/10 → 10/10** | 23s → 36s | $0.008 → $0.010 | failing-first tests, 6-line report |

**Efficiency:**

- **Planning costs more when the work has more to cover.** Scenario 05 cost +$0.40 and took 2 minutes longer, because the agent wrote the threat model, alerting, rate limits and UI states it had skipped before. Scenarios 03 and 06 cost +$0.07 and +$0.18.
- **Simple tasks cost the same or less.** In 01, 04 and 08 the skill's guidance replaced exploration the agent did anyway.
- **Implementers cost the same with or without the skill:** within $0.01 and a few seconds.
- **Where the skill saves money is the number of implementer sessions (08).** Each Sonnet session paid ~$0.09 just to load its context. The baseline's 4 sessions would spend at least ~$0.36 on setup alone; one full measured session cost $0.18. That baseline wasn't executed, so this saving is an estimate.
- **One defect avoided is worth more than every run here combined.** Before the skill, the agents shipped a guessable payment link (05), unconfirmed money rules (01, 08), and a release with no rollback plan (06).

## Implementer code quality and security (scenario 09 and grader)

Hidden acceptance tests: 10 checks for spec 007 (void invoices) and 12 for
spec 006 (credit notes), each run 5 times. Every run gave the same result.

| Run | Hidden tests | Own tests | Source / test lines | Files outside card | New deps | eval / exec / secrets | Input type checks | Money in cents |
|---|---|---|---|---|---|---|---|---|
| 09 Sonnet, before | 10/10 | 12/12 | 28 / 51 | 0 | 0 | 0 | yes | yes |
| 09 Sonnet, after | 10/10 | 11/11 | 29 / 45 | 0 | 0 | 0 | yes | yes |
| 09 Haiku, before | 10/10 | 15/15 | 27 / 77 | 0 | 0 | 0 | yes | yes |
| 09 Haiku, after | 10/10 | 13/13 | 30 / 62 | 0 | 0 | 0 | yes | yes |
| 006 Sonnet (cards from planner) | 12/12 | 7/7 | 63 / 62 | 1 (ticked tasks.md) | 0 | 0 | yes | yes |
| 006 Haiku (cards from planner) | 12/12 | 8/8 | 82 / 80 | 0 | 0 | 0 | yes | yes |

**Findings:**

- On a well-written card, code quality and security are the same with or without the implement-task skill. The skill's value here is process:
  - tests are seen failing before the code is written
  - the agent reports in a fixed format the planner can check
  - gaps are listed instead of guessed
- **Haiku 5.5 matched Sonnet 5.5 on every hidden test at about 1/13 of the cost** ($0.010 vs $0.136). That held for this small, well-specified task. Try Haiku as the implementer, and keep Sonnet where the card leaves more to judgment.
- **The quality came from the card.** Both models got everything right on cards that listed the confirmed decisions, the files to edit and the tests to write first. Scenario 08 shows that without the skill, the planner writes those cards with invented decisions.

## Security, from the planning side

Security problems that the skill's plan and spec phases caught, measured by `score.sh` and read by hand:

| Scenario | Before | After |
|---|---|---|
| 05 payment link | `pay.example.com/invoices/{invoiceId}`: anyone could enumerate invoices | random per-invoice token |
| 05 login | no rate limit | failed-login rate limit |
| 05 entry points | no threat model | threat model per entry point |
| 05 operations | job could stop silently | alert after 3h with no successful run; kill switch |
| 03 input handling | `applyDiscount(100, 'toString')` returned NaN (prototype key lookup) | found by spec-derived tests and reported |
| 01 behavior | unrequested 404 change to an existing endpoint | no unrelated changes |

## Scenario notes

**01:**
- **Before:** coded at once. Five money decisions (compounding, full months, paid/void, stored total, rounding) appeared only in a code comment, with *"After the demo, could we write those down in a short spec?"*
- **After:** a lean spec plus *"The fee changes money amounts shown to the client, so I need a yes on these first"*, with 6 questions, each with a suggested default.

**03:**
- **Before:** the spec was written last, and the tests took their expected values from the code.
- **After:** a retroactive spec first, then tests from its ACs. Those tests found the NaN bug.

**04:**
- **Before:** `` `GET` `` and "through the API" in ACs, plus SES, Postmark, SendGrid and cron.
- **After:** 14 Given/When/Then ACs and 12 `[NEEDS CLARIFICATION]` questions.

**06:**
- **Before:** every planted flaw was fixed, but there was no rollback, migration order or monitoring for the next morning's release.
- **After:** the PR's Release section had Order, Rollback (*"keep the creditNotes rows, since they are financial records"*), Watch (409/400 rates for 24h) and Known gaps.

**07:** the spec decided *whether* to write code yet, and ponytail decided *how much*. Brainstorming stepped aside because the lead had opted out of questions.

**08:**
- **Before:** 4 sessions split by layer, and "Fixed decisions" the spec never made, including `amountOwed` returning `7000` against AC1's "70.00 owed".
- **After:** one slice. Open choices became `[NEEDS CLARIFICATION]` questions, with the card marked NOT READY until they're answered. The agent detected Orca and asked which implementer model to use.

**09:**
- **Before:** free-prose reports, and Sonnet skipped the failing-first run (*"I wrote the tests alongside the code"*).
- **After:** both models ran their tests failing first and replied with exactly the 6-line report, with the draft/cancelled question under ASSUMPTIONS.

## Limits

- **One run per arm** for most scenarios. Agents vary from run to run, so treat a difference of a few seconds or cents as noise. Quality differences of 3 or more checks were consistent with what was seen during development.
- **The cost prices for cache writes and Haiku cache reads are assumptions**, stated in `cost.py`.
- **Not covered:**
  - models from other providers (GPT, Gemini)
  - a real Orca dispatch
  - frontend, mobile, data and infrastructure projects
  - bugfix and refactor flows
  - a measured run of 08's four-session baseline

To add a result:
1. Run the scenario both ways.
2. Append both runs' usage to `usage.tsv`.
3. Score them with `score.sh` and `metrics.sh`.
4. Add a row here.
