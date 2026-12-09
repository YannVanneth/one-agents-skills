# Testing and QA (Phases 4–6)

The cases come from spec.md's Test design lines. This file decides the level
each test runs at, what else QA checks, and how deep to go.

## Level: the lowest one that proves the AC

| The AC is about | Test level |
|---|---|
| A rule, calculation or state change | Unit |
| The database, a queue, a file, an email or payment provider | Integration: real database; a fake only at the network edge |
| An interface another team or service calls | Contract: request and response shape, status codes, error format |
| A journey a person does in a browser or app | End-to-end, one per critical journey (`playwright`) |
| Many inputs that share a rule (parse ↔ format, money math, sorting) | Property-based (fast-check, Hypothesis, jqwik): "for any input, X holds" |

## Input validation

For each input the feature accepts, one rejection test per rule:
- Shape: required, type, format, length, range, allowed values.
- Meaning: the record exists, belongs to the caller, and its state allows this.

Each test asserts the error code and message **and** that nothing was stored or
sent. The server decides; checks in the browser or app are only for the user's
convenience. Accept known-good values (allowlist) rather than block known-bad ones.

## Non-functional requirements

Every NFR with a number gets a test that measures it:
- Performance: a load test at the expected traffic, asserting the NFR's p95 (k6, Gatling, Locust).
- Accessibility: an automated scan (axe) plus one pass with the keyboard only.
- Reliability: stop a dependency in the middle of a run; the result matches the spec.
- Security: the negative tests from security.md.
- Compatibility: the browsers, devices or versions the spec names.

## A good test

- Named after its AC: `AC3 given due today, when the check runs, no email`.
- Asserts what a user or caller can see (the response, the stored row, the email sent), not which internal function was called.
- Same result every run: fixed clock, seeded random numbers, waits on a condition (never `sleep`), and each test creates its own data.
- A bug fix starts with a failing test that reproduces the bug, and the test stays as a regression test.

## Depth follows risk

Money, auth, personal data, deleting or anything that can't be undone: every
Test design line has a test, and a mutation check. Break the code on purpose
(flip a `<`, drop a check) and see a test fail, by hand or with a mutation tool
(Stryker, mutmut, PIT). Low-risk changes: the main case plus one rejection.

## After the suite passes

1. **Exploratory testing**, for any change a person sees: 15–30 minutes on one
   charter, "Explore <area> with <data or tool> to find <risk>". Each real bug becomes
   an AC and a regression test.
2. **Validation:** the tests check that the code matches the spec; the owner
   checks that it solves the problem. Offer a demo or acceptance run of the
   ACs, and record the answer in Decisions.
3. **Smoke test after deploy:** the 2–3 checks in the Release section's Watch line.
