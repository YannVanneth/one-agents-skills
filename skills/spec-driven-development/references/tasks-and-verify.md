# Tasks, Implementation and Verification (Phases 4–6)

## tasks.md

```markdown
# Tasks NNN: <feature name>
Spec: ./spec.md  Plan: ./plan.md

- [ ] T1 <setup step> (plan §3)
- [ ] T2 AC1: test first, then code — <given/when/then in ≤ 15 words>
- [ ] T3 [P] AC2, AC3: test first, then code — <...>
...
- [ ] Tn Verify: every AC has a passing test; spec status → Implemented
```

Rules:
- Each task is small (≲ 1 hour) and names the AC or plan section it serves.
- Every AC is in a task that writes its failing test first, then the code.
  One line per task; group ACs that touch the same code.
- Security controls and UX states from the plan are tasks too, including
  negative tests (wrong user refused, invalid input rejected).
- Test tasks take their cases from spec.md's Test design lines, at the level
  [testing.md](testing.md) picks.
- Order by dependency: data/migrations → core logic → interfaces → UI → ops (alerts,
  flags) → docs. Mark independent tasks `[P]`.
- Tick tasks in tasks.md as you finish them, so anyone can resume the work.

## Implementing

- Work one task at a time, in order. Write the failing test, then the code.
- Expected values in tests come from the spec's ACs, never from running the code.
- If implementation reveals the spec is wrong or incomplete: stop, update spec.md
  (and plan/tasks), tell the user, then continue. Code never silently disagrees with spec.
- Nothing goes in the diff that no task covers.

## Verifying (before saying "done")

Run through this and report the result to the user:

1. Test suite passes — run it and read the output; don't assume. Then the
   checks in [testing.md](testing.md) "After the suite passes".
2. Make a table: each AC → the test that proves it → pass/fail. Any AC with no test
   is not done.
3. Diff review: every changed behavior traces to an AC. Anything else is reverted
   or added to the spec and mentioned.
4. Security pass (security.md) on the actual diff, not just the plan.
5. Update spec.md: Status → Implemented, Decisions reflect what shipped, remaining
   `[NEEDS CLARIFICATION]` listed as known gaps.
6. The PR/commit description links the spec and lists any decisions still awaiting
   confirmation.
7. If it is going to production, the PR description has a **Release** section with
   all four filled in (write "none" only when true):
   - Order: migrations / config / flags / code, and which step can run before which
   - Rollback: the exact steps to undo it, including data the new code wrote
   - Watch: the log line, metric or alert to check after deploy, and for how long
   - Known gaps: open questions, missing pieces, risks accepted for this release
