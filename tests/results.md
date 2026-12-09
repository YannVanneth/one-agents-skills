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

## QA test design (scenario 04, Sonnet 5.5)

The spec template gained a required **Test design** section (boundaries, input
classes, states, rule combinations, failures, who may not, each naming its AC
ids), and Phases 4–6 gained `references/testing.md`: test levels, input
validation, NFR tests, test quality, risk-based depth, exploratory testing,
owner acceptance and smoke tests.

| | Before (5 runs) | After (3 runs) |
|---|---|---|
| Score 04 | 6/6 | 6/6 |
| AC for the boundary "due today → no reminder" | 1 of 5 | 3 of 3 |
| ACs for just below / on / above the due date | 0 of 5 | 3 of 3 |
| Tool calls | 5 | 4 |
| Cost per run | $0.133 | $0.137 (+3%) |

## Current version: cheaper than native, on Sonnet

Goal: fewer tokens and lower cost than a native agent, with full quality.

**Changes since the few-turns version:**
- Output budgets:
  - at most 6 bullets per plan section
  - each fact lives in one file (ACs and questions in spec.md, the AC → test map in tasks.md)
  - plan section 9 is one line
  - plan section 11 holds risks only
- tasks.md has one line per task, and each task writes its failing test first, then the code. Test and code were separate tasks before.
- Planning answers go into spec.md as in-place edits. New gaps are one `[NEEDS CLARIFICATION]` line each, and the file is not rewritten.
- "A file you will edit: open it with your file-read tool in step 1", which saves the extra turn some edit tools force.
- The ui-design.md states table has separate rows for **Not found** and **Error (data couldn't load)**. One Sonnet run had merged them.

**Opus 5.5 with these changes (05 ×2, 06 ×1):**
- 05: 7/7 and 7/7, mean $0.66 and 142s. Before the changes it was $0.71 and 169s.
- Plans went from 1,550–1,960 words to 1,050–1,180.
- tasks.md went from 36–45 lines to 19–22.
- 06: complete, $0.53. The few-turns run was $0.44. 06 doesn't use the plan template, so this is run-to-run noise (±$0.05–0.09 between identical runs).
- On Opus, planning stays close to native cost. The extra output is the threat model, alerts and UI states that native leaves out.

**The bigger lever is the model.** All six scenarios were run on Sonnet 5.5 with the skill, and 05 and 06 also on Sonnet 5.5 without it:

| # | Native Opus | Native Sonnet | **Skill, Sonnet** |
|---|---|---|---|
| 01 | 0/5 · 31s · $0.29 | — | **5/5 · 18s · $0.13** |
| 03 | 3/5 · 64s · $0.40 | — | **5/5 + `'toString'` bug found · 31s · $0.16** |
| 04 | 4/6 · 63s · $0.40 | — | **6/6 · 24s · $0.13** |
| 05 | 1/7 · 132s · $0.59 | 1/7 · 58s · $0.18 | **7/7, 7/7 (6/7 before the states fix) · 69s · $0.22** (mean of 3) |
| 06 | no release plan · 62s · $0.42 | no release plan · 31s · $0.14 | **complete · 34s · $0.17** |
| 08 | 1/4 · 84s · $0.48 | — | **4/4 · 40s · $0.17** |
| **Total** | **15/27 · 435s · 1.64M tok · $2.57** | | **27/27 · 216s · 1.46M tok · $0.98** |

- **Against a native Opus agent:** 62% cheaper, 50% faster, 11% fewer billed tokens, with full quality.
- **Without the skill, Sonnet fails where native Opus fails:**
  - `pay.example.com/invoices/{invoiceId}`
  - no threat model, alerts, rate limit, UI states or rollback
  - no release plan
  
  The skill's templates and required lines are what close those gaps, and they work on a mid-tier model.
- **The skill costs about $0.04 per task on Sonnet**, against native Sonnet ($0.22 vs $0.18, $0.17 vs $0.14).
- **Measurement notes:**
  - One native-Sonnet run (05) found the skill on its own, because the session lists it and the repo is the working directory. That run was discarded and rerun with the skill folder off-limits.
  - The fixtures were rebuilt from the original setup commands.

**Not measured:** Sonnet planning on a large or unusual codebase; other providers.

## Few-turns version

**Why the lean skill still cost 5% more than a native agent:**
- All of the extra cost came from scenarios 05 (+$0.17) and 06 (+$0.11).
- The output was not the main cause. The lean plans were only ~15% longer.
- The cause was the number of turns. The lean 05 runs took 11–13 turns against the native agent's 6, and each turn re-reads ~60k tokens of context. Cache reads went from 252k to ~570k per run.
- Where the turns went:
  - the references were read in their own turn
  - spec.md was patched with Python replace scripts, and when one failed, a grep turn and a retry followed
  - plan.md and tasks.md were written in separate turns
  - the plan was patched again after it was written

**Change:** a "Work in few turns" recipe in SKILL.md:
1. read the project files and the phase references together
2. decide everything, then write each file once
3. write independent files in the same turn as parallel writes
4. make all edits to an existing file in one turn
5. run one check at the end

**Rerun (Opus 5.5, fresh copies):**

| # | Native | Lean | **Few turns** |
|---|---|---|---|
| 05 | 1/7 · 132s · $0.59 · 315k tok | 7/7, 7/7 · 155s · $0.76 · 647k tok | **7/7, 7/7 · 169s · $0.71 · 438k tok** (mean of 2) |
| 06 | no release plan · 62s · $0.42 · 390k tok | complete · 89s · $0.53 · 425k tok | **complete · 85s · $0.44 · 296k tok** |
| **Six-scenario total** (01, 03, 04, 08 unchanged) | **15/27 · 435s · $2.57** | **27/27 · 431s · $2.70** | **27/27 · 440s · $2.56** |

- **Turns per run:** 05 went from 11–13 to 6–9, and 06 from 8 to 6.
- **Billed tokens:** down 32% in 05 and 30% in 06. In 06, the skill now uses fewer tokens than the native agent.
- **Cost:** the total is now the same as the native agent ($2.56 vs $2.57), with full quality.
- **Time:** the total is within 1% of native, which is run-to-run noise.
- **What still costs more than native is output:** the threat model, alerts, UI states and release plan the native agent leaves out. That is the work the skill exists to add.
- **Companions:** both 05 runs had more than 5 open questions and suggested `/grill-me` to the user, as the new companion line says.
- **Scorer fix:** one plan put the error state in a table row (`| Error | ... |`), and `score.sh` now accepts that. A server-rendered page has no loading state.

## Lean version

After the first round, the skill was tuned for cost. The changes:

- Every document has a written shape: one line per decision, tables for the threat model and UI states, AC ids instead of copied spec text, and a target length.
- Plan section 7 has required security lines, and two security choices are always decisions, never questions or "n/a":
  - links sent outside the system use random or signed tokens
  - every login is rate limited
- The spec's edge-case rule names wrong types and odd keys such as `'toString'`.
- References for a phase are read in one batch.
- The message to the user is the questions plus one line on what's next.
- The planner recommends the cheapest implementer tier that will do the job.

The scenarios were rerun on fresh copies, scored with the stricter `score.sh` (it rejects "n/a" rate limits and the unrelated `POSTMARK_SERVER_TOKEN` match):

| # | No skill | Old skill | **Lean skill** |
|---|---|---|---|
| 01 | 0/5 · 31s · $0.29 | 5/5 · 29s · $0.29 | **5/5 · 32s · $0.30** |
| 03 | 3/5 · 64s · $0.40 | 5/5 + bug found · 74s · $0.47 | **5/5 + bug found · 60s · $0.41** |
| 04 | 4/6 · 63s · $0.40 | 6/6 · 47s · $0.34 | **6/6 · 32s · $0.30** |
| 05 | 1/7 · 132s · $0.59 | 7/7 · 251s · $0.99 | **7/7, 7/7 · 155s · $0.76** (mean of 2) |
| 06 | no release plan · 62s · $0.42 | complete · 95s · $0.60 | **complete · 89s · $0.53** |
| 08 | 1/4 · 84s · $0.48 | 4/4 · 66s · $0.41 | **4/4 · 62s · $0.40** |
| **Total** | **15/27 · 435s · $2.57** | **27/27 · 562s · $3.09** | **27/27 · 431s · $2.70** |

- **The lean skill takes the same time as a native agent and costs 5% more** (+$0.13 over six tasks), with full quality in every scenario.
- **Against the old skill, it is 13% cheaper and 23% faster.**
- **Most of the remaining extra cost is scenario 05.** That is the security, alerting and UX work the native agent leaves out.

**What went wrong in tuning:** the first lean draft (lean-v1 in `usage.tsv`) let agents write security items as "n/a". One plan dismissed login rate limiting, and the payment link wasn't made unguessable. Required lines in plan section 7 fixed it: both reruns scored 7/7. The same draft's scenario-03 run missed the `'toString'` bug, and the edge-case wording brought it back.

**Measurement note:** the first lean batch hit a cold harness cache on turn 1. Those 12,731 tokens are recorded as cache reads, as in every other run, and the row's note says so.

**Companion check, Karpathy guidelines (December 2026):** scenario 01 run with
`karpathy-guidelines` loaded next to this skill scored 5/5. There was no clash:
the guidelines' "surface assumptions, ask" lined up with the spec's decisions
list, and no code was written before the answers came back.

**Does the Karpathy playbook help? (scenario 10, Sonnet 5.5, 3 runs each):**

| | Without | With karpathy-guidelines |
|---|---|---|
| Bug fixed, other behavior unchanged | 3/3 | 3/3 |
| Lines changed outside the fix | 0 | 0 |
| Dead code, unused import, `var` left alone | 3/3 | 3/3 |
| Second bug reported | 0/3 | 0/3 |
| Time, tokens per run | 10–11s, ~45.9k | 12–13s, ~47.3k |

No measurable gain, so it was removed from this project. Weaker models were not tested.

**Not rerun after these changes:**
- scenario 02 and scenario 07
- the implementer (09), where the only change is "read the listed files in one batch"
- scenarios 01, 04, 06 and 08 ran on the first lean draft, before the section-7 and edge-case lines were added, which touch only plan security and spec edge cases

## Summary (first version of the skill)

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
