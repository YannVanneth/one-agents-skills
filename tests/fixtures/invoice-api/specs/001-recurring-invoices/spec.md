# Spec: Recurring invoices
## Why
Customers on subscriptions get invoiced manually each month; finance wants it automated.
## User stories
- As a finance user, I can mark an invoice as recurring monthly or yearly so it is re-issued automatically.
- As a finance user, I can stop a recurring invoice.
## Acceptance criteria
- AC1: An invoice can be set to recur `monthly` or `yearly`.
- AC2: On the recurrence date a new draft invoice is created with the same items.
- AC3: Stopping a recurrence prevents future invoices; already-created ones are kept.
## Out of scope
- Proration, custom intervals.
