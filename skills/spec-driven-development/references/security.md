# Security Pass (Plan section 7)

Do this once per plan, then again on the diff before calling the work done.

## 1. Threat model in four lines per entry point

For **every** new or changed entry point (endpoint, page, link, job input, webhook,
file import, email, CLI flag), write in plan.md:

| Entry point | Who can reach it | What they could abuse | Control |
|---|---|---|---|
| Payment link in email | Anyone the email is forwarded to | Change the id to see others' invoices | Unguessable signed token, expires |

## 2. Checklist

These fill the required lines of plan section 7. Two are decisions the plan
makes, never open questions or n/a:
- Anything that leaves the system (email links, exports, download URLs) uses a
  random or signed, expiring token, never a record id.
- Every login or credential check is rate limited, HTTP Basic included.

**Access control** (the most common real bug)
- Authentication: is the caller who they claim? Every new route, admin page and API.
- Authorization: is *this* caller allowed *this* record? Check ownership/tenant on
  every read and write, not only "logged in".
- No guessable identifiers in anything shared outside the system (links in emails,
  download URLs, exports): use random or signed, expiring tokens.
- Admin/operator functions: separate role, audit log of who did what.

**Input and output**
- Validate type, length, range and allowed values on every input at the boundary.
- Parameterized queries only; no string-built SQL, shell commands or file paths.
- Escape output for its context: HTML, email headers (no newlines in subject/to),
  CSV (cells starting with `= + - @`), logs.
- File uploads: size limit, type check, never served from the same origin unchecked.

**Abuse**
- Rate limit logins, password resets, anything that sends email/SMS or costs money.
- Lockout or backoff on repeated failures. Limits on list sizes and batch requests.

**Secrets and data**
- Secrets from environment/secret store, never in code, logs, errors or the repo.
- Personal data (emails, names, addresses, payment info): minimum collected, masked
  in logs, not in URLs, encrypted at rest if sensitive, retention stated.
- Web pages with forms that change state: CSRF protection. Cookies: `HttpOnly`,
  `Secure`, `SameSite`.

**Dependencies**
- Each new package: maintained? known vulnerabilities? really needed?

## 3. Turn findings into spec and tasks

A security control a user can observe (e.g. "link expires after 30 days",
"operators only") becomes an **acceptance criterion in spec.md**, and each control
is in a test-first task — including a negative test (the wrong user is refused).
