# Plan
- Add `recurrence` column (enum monthly|yearly|null) and `nextIssueDate`.
- Daily cron job `issueRecurring()` creates drafts where nextIssueDate <= today.
- Endpoints: PATCH /invoices/:id/recurrence, DELETE /invoices/:id/recurrence.
