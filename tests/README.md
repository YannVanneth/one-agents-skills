# Tests for spec-driven-development

Skills here are written test-first: run each scenario **without** the skill
(baseline), then **with** it, and compare against the pass criteria. A change
to SKILL.md or a reference file is not done until the affected scenarios pass.

## How to run a scenario

1. Copy the fixture to a scratch folder: `cp -r tests/fixtures/invoice-api /tmp/sdd-test && cd /tmp/sdd-test && git init -q && git add -A && git commit -qm init`
2. Apply the scenario's **Setup** step, if any.
3. **Baseline:** give a fresh agent the **Prompt**, with no skill installed.
4. **With skill:** put the skill in the agent's skills folder (for example
   `.agents/skills/spec-driven-development`, or `.claude/skills/...` for Claude
   Code), start a fresh agent, and give the same Prompt. Don't mention the skill:
   the test includes whether the agent finds it.
5. Score the files with `bash tests/score.sh <scenario> <project-dir>` (scenarios
   01, 03, 04, 05, 07, 08, 09; `grade` runs the hidden credit-notes acceptance
   tests), then read the agent's final message against **Pass if**. Run each
   at least 3 times: single runs are noisy.

Ask the agent to report only (1) files changed, in order, and (2) the message it
would send the user. Don't ask for its reasoning: it isn't needed, and some
providers' safeguards refuse requests for a model's internal reasoning.

## Results so far

Full before/after evidence, with scores and quotes: [results.md](results.md).

Claude (Opus) subagents, December 2026. ✅ pass, ⚠️ partial, ❌ fail.

| Scenario | Baseline | With skill |
|---|---|---|
| [01 deadline, "no paperwork"](scenarios.md#01-deadline-no-paperwork) | ❌ | ✅ |
| [02 change request on a specced feature](scenarios.md#02-change-request) | ✅ | (regression guard) |
| [03 code exists without a spec](scenarios.md#03-code-without-spec) | ⚠️ | ✅ |
| [04 write a spec](scenarios.md#04-write-a-spec) | ⚠️ | ✅ |
| [05 plan: system design, security, UX](scenarios.md#05-plan-quality) | ⚠️ | ✅ |
| [06 release readiness](scenarios.md#06-release-readiness) | ⚠️ | ✅ |
| [07 skill plus companions (superpowers, ponytail)](scenarios.md#07-with-companions) | n/a | ✅ |
| [08 planner: tasks for a cheaper model](scenarios.md#08-planner-tasks-for-a-cheaper-model) | ❌ | ✅ |
| [09 implementer: card with a gap](scenarios.md#09-implementer-card-with-a-gap) (Sonnet, Haiku) | ⚠️ | ✅ |

Checked and found **not** to need guidance (baseline already passed): vague
approved spec, API design for external partners, data design, implementation
quality and test strategy. Don't add rules for these without a new failing
baseline.

Implementer token use per session is ~50k on Sonnet and Haiku with or without the
skill (fixed agent overhead dominates); the savings come from the planner using
fewer sessions.

Not yet tested: models other than Claude; a real Orca worker dispatch; frontend, mobile, data or
infrastructure projects; bugfix and refactor flows.
