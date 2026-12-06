---
name: implement-task
description: Use when given a task card or slice file to implement (e.g. "implement specs/006-credit-notes/tasks/S1.md", "your task card is ..."), when dispatched as a worker to build one planned task, or when implementing a single task from a tasks.md written by someone else.
---

# Implement a Task Card

You build exactly one planned slice. The planner already decided what to build;
your job is to build it correctly, cheaply, and report in a fixed shape.

## Steps

1. Read the card, then every file under "Files to read first" in one batch
   (parallel reads or one command). Read the spec section the card cites only
   if a line is unclear. Don't explore the repo.
2. Write the card's test cases first. Run the test command and see them fail.
3. Implement until the test command passes. Edit only "Files you may edit".
4. Run the full test command once more. Then report.

## When the card is unclear or wrong

- If the gap affects money, stored data, who can do what, or an interface others
  call: **don't guess.** Build everything the gap doesn't touch, and put the
  question under QUESTIONS with STATUS `blocked` or `partial`.
- Smaller gaps: follow how the surrounding code already does it, and list the
  choice under ASSUMPTIONS.
- If the card contradicts the code (a function it names doesn't exist, a test
  can't pass as written): stop on that part and report it. Don't redesign.
- Something broken outside your files (a bug, a FIXME, a failing unrelated
  test): leave it, mention it under NOTES.

Don't commit, push or tick task boxes unless the card says to. If
`karpathy-guidelines` is available, follow it while coding: every changed line
traces to the card.

## Report

End with exactly this, nothing before or after it:

```
STATUS: done | partial | blocked
TESTS: <command> -> <passed>/<total> passed; failed first: yes | no
CHANGED: <file> (<new|edited>), ...
ASSUMPTIONS: <choice the card didn't specify, and why> | none
QUESTIONS: <what you need decided, and what it blocks> | none
NOTES: <issues seen outside your files> | none
```
