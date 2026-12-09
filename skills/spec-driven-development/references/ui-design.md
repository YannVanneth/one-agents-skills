# User Experience Pass (Plan section 8)

Required whenever a person sees anything new: a page, form, email, notification,
error message, CLI output or exported file.

## For each screen or message, write down

Keep it to a short block per screen: one line each for purpose, content and
actions, the states table, then the copy.


- **Purpose:** what the person came to do, in one sentence.
- **Content:** the fields/columns shown, in priority order, with formats
  (dates, money with currency, time zone shown to the user).
- **States** — every one, not just the happy path:
  | State | What the person sees |
  |---|---|
  | Loading | |
  | Empty (no data yet) | Explain why it's empty and what to do |
  | Success / normal | |
  | Partial / too much data | Pagination, truncation, search |
  | Not found | The id or record doesn't exist |
  | Error (data couldn't load: database, network, timeout) | Plain-language cause + what to do next; no stack traces |
  | No permission | |
- **Actions:** each button/link, what it does, confirmation for destructive actions,
  what happens on double submit.
- **Copy:** the actual words for titles, buttons and errors; for an email, the
  subject and a body of at most 5 lines. They are part of the design.

## Baselines

- Follow the existing design system/components of the project; don't invent new styles.
- Accessibility: keyboard reachable, visible focus, labels on inputs, color is never
  the only signal, sufficient contrast, meaningful alt text.
- Responsive: works at phone width if the audience may use a phone.
- Emails: plain-text alternative, clear sender and subject, one primary action,
  works without images, unsubscribe/contact info where required.

## Put it in the spec too

User-visible behavior from this pass (e.g. "empty history shows 'No reminders sent
yet'") goes into spec.md as an acceptance criterion so it gets a test.
