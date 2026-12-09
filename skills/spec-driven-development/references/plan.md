# Writing the Technical Plan (Phase 3)

plan.md says **how** the spec will be built. Every section traces back to spec
requirements (cite FR/AC ids). If the plan needs something the spec doesn't say,
stop and update the spec first.

## Shape: a list of decisions, not an essay

- Each section is bullets, one line each: `- <decision> — <reason or AC id>`.
  The threat model and UI states are tables.
- Cite AC ids; never copy spec text into the plan.
- Code appears only as one-line signatures, field lists and error codes.
- A section with nothing to decide is one line: `n/a — <why>`.
- Budget: at most 6 bullets per section, plus the tables. The whole plan is
  400–900 words.
- Each fact lives in one file: ACs in spec.md, open questions in spec.md, the
  AC → test map in tasks.md. The plan cites them by id.

## Template

```markdown
# Plan NNN: <feature name>
Spec: ./spec.md (status: Approved)

## 1. Context
Files, modules and data this builds on (≤ 3 bullets). Gaps found.

## 2. Architecture
Components and data flow, one bullet each. New dependencies and why.

## 3. Data model
`table.field type constraint` per line. Migration, backfill, old rows.

## 4. Interfaces
One line each: signature or route, errors, who may call it. Breaking changes listed.

## 5. Behavior details
Only rules the spec leaves to engineering: state transitions, ordering, idempotency.

## 6. Failure modes and operations      ← see system-design.md
## 7. Security                          ← see security.md
Threat model table, one row per entry point. Then these lines, all required:
- Access control: <authentication; per-record authorization; how links sent outside are tokenized>
- Abuse: <rate limit on every login, credential check, email/SMS send and paid call>
- Input/output: <validation at the boundary; escaping for HTML, email headers, CSV>
- Secrets and PII: <where secrets live; what personal data is masked or deleted>
- n/a: <other checklist items that don't apply — why>
## 8. User experience                   ← see ui-design.md (if anyone sees new output)

## 9. Testing strategy
One line: test levels and tools, picked with testing.md. The AC → test map is tasks.md.

## 10. Rollout and rollback
Flag/dry-run, migration order, how to turn it off, how to undo the migration.

## 11. Risks
Risks accepted, one line each. Questions go in spec.md.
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
