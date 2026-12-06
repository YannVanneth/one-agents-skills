# System Design Pass (Plan section 6, plus 2–5)

Answer each question in plan.md in one line. Put the ones that don't apply
together on one line: `n/a: retention, scale — <why>`. Skipping a question
silently is not allowed.

## Data
- What is the source of truth for each new field? Can two places disagree?
- Migration: does it lock a big table? Is the backfill safe to re-run?
  Can the old code run against the new schema during deploy?
- What happens to existing rows that predate the feature?
- Retention: how long is the data kept, and who deletes it?

## Correctness under real conditions
- **Idempotency:** if this request/job runs twice (retry, double click, two workers),
  what happens? Name the mechanism (unique constraint, idempotency key, conditional update).
- **Concurrency:** what if two actors change the same record at once?
- **Time:** which time zone? Month ends, leap years, DST, clock skew between machines.
- **Partial failure:** step 2 of 3 fails — what state is left, and how is it repaired?
- **External calls:** timeout, retry with backoff, which errors are permanent,
  what if the call succeeded but we never got the response?

## Scale
- Expected volume now and in a year (rows, requests/sec, job batch size).
- Queries that scan: add an index or paginate. Jobs that load "all rows": batch them.
- Anything unbounded (lists, retries, file sizes, loops) gets a limit.

## Operations
- **Observability:** what log line, metric or alert tells you it's working —
  and, more importantly, that it **stopped** working? A scheduled job that silently
  dies needs an alert on "hasn't succeeded in N hours".
- **Kill switch:** how is the feature turned off in production without a deploy?
- **Rollout:** dry run / feature flag / small cohort first? What is checked before widening?
- **Rollback:** how is the change undone, including data written by the new code?

## Interfaces
- Is any existing response, event or file format changing? That is a breaking change:
  list consumers, version it or make it additive.
- Error responses: consistent shape and status codes with the rest of the API.
