# Writing the Technical Plan (Phase 3)

plan.md says **how** the spec will be built. Every section traces back to spec
requirements (cite FR/AC ids). If the plan needs something the spec doesn't say,
stop and update the spec first.

## Template

```markdown
# Plan NNN: <feature name>
Spec: ./spec.md (status: Approved)

## 1. Context
What exists today that this builds on or changes (files, modules, data). Gaps found.

## 2. Architecture
Components and how data flows between them. Diagram if > 3 components.
New dependencies and why (each one is a cost).

## 3. Data model
New/changed tables, fields, types, constraints, indexes. Migration + backfill for
existing rows. What happens to old data.

## 4. Interfaces
Endpoints / events / jobs / CLI: request, response, errors, who may call it.
Changes to existing responses are breaking changes — list them explicitly.

## 5. Behavior details
Algorithms, state transitions, time/date rules, ordering, idempotency.

## 6. Failure modes and operations      ← see system-design.md
## 7. Security                          ← see security.md
## 8. User experience                   ← see ui-design.md (if anyone sees new output)

## 9. Testing strategy
Which AC is covered by which kind of test (unit / integration / end-to-end).

## 10. Rollout and rollback
Flag/dry-run, migration order, how to turn it off, how to undo the migration.

## 11. Risks and open questions
```

## Rules

- Sections 6 and 7 are **never empty**. If something truly doesn't apply, write one
  line saying why (e.g. "7: no new entry points, no new data — internal refactor").
- Section 8 is required whenever a person sees anything new: page, email, notification,
  error message, CLI output, exported file.
- Prefer the project's existing patterns, libraries and conventions over new ones;
  say when you deviate and why.
- Record each significant choice with the alternative you rejected in one line
  ("Postgres unique index, not an app-level lock: survives concurrent runners").
