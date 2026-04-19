# Business Rules

## Section 1: Core Rules

### 1.1 No Past Start Dates
A `TimeOffRequest` start date must be today or in the future.
Validation fires on create and update while the request is still pending.
Raise a model validation error — do not silently adjust the date.

### 1.2 Overlapping Request Detection
Only requests in `pending`, `approved`, or `manager_approved` status block a date range.
`denied` and `cancelled` requests are ignored when checking for overlaps.
A new request overlaps an existing one when its date range intersects any
blocking request for the same user.
Overlap check runs on create and on any update that changes `start_date`
or `end_date`.
Raise a validation error listing the conflicting request ID.

### 1.3 Annual Vacation Day Cap
Each employee has an annual vacation day allowance (default: 20 business
days per calendar year).
`business_days` is computed via `before_validation` using the Mon–Fri
business-day count between `start_date` and `end_date` inclusive.
The cap check sums `business_days` across all `pending`, `approved`, and
`manager_approved` vacation-type requests in the same calendar year for
the user, then adds the current request's `business_days`.
If the total exceeds the employee's allowance the request is rejected with
a validation error stating how many days remain.

### 1.4 Approval Rules by Duration
Requests of **5 business days or fewer** follow single-step approval:
the employee's direct manager approves and the request moves to `approved`.

Requests of **more than 5 business days** follow two-step approval:
1. Manager approves first — status moves to an intermediate `manager_approved` state.
2. An admin then performs final approval — status moves to `approved`.

Approving either step creates an `Approval` record linking the approver,
the request, and the step (`manager` or `admin`).

### 1.5 Manager Hierarchy Validation
A manager may only approve requests from their direct reports
(users where `users.manager_id = current_user.id`).
An admin may approve any request at any step.
Attempting to approve a request outside this scope raises a Pundit
`NotAuthorizedError`.

---

## Section 2: Extended Validations

### 2.1 Denied and Cancelled Requests Free Dates
Changing a request's status to `denied` or `cancelled` immediately
removes it from the blocking set for overlap and cap calculations.
No further action is needed to re-open those dates.

### 2.2 Only Pending and Approved Block a Range
When computing overlaps or the annual cap, the query must filter to
`status IN ('pending', 'approved', 'manager_approved')` only.
`denied` and `cancelled` requests must be excluded from both calculations.

### 2.3 Vacation Cap Override by Admin
The default cap is **20 business days** per calendar year stored on the
`users.vacation_days_per_year` column (integer, default 20, not null).
An admin may update this column for any individual employee.
Cap enforcement always reads the current value from the user record at
validation time — no caching.

### 2.4 Two-Step Escalation When Manager Is on Vacation
Before routing a >5-day request to the manager for step 1, check whether
the manager has an `approved` `TimeOffRequest` whose date range overlaps
with the requested dates (start_date..end_date of the new request).
If the manager will be on vacation during any part of the requested period,
skip the manager step entirely and route directly to an admin for
single-step approval.
Record the escalation reason on the `Approval` record via an optional
`notes` string column ("Manager on vacation during requested dates — escalated to admin").

### 2.5 Employee Cancellation Window
An employee may cancel their own `approved` request only if
`start_date - Date.today >= 10`.
Cancellations within 10 calendar days of the start date are rejected with
a validation error.
There is no day restriction for cancelling a `pending` request — those
may be cancelled at any time before a decision is made.
Cancellation sets status to `cancelled` and enqueues a notification.

### 2.6 Self-Approval Prohibition
No user may approve a request they submitted, regardless of role.
This is enforced at the policy level (`Approval` Pundit policy) and also
as a guard in `ApprovalService` before persisting the `Approval` record.
Attempting self-approval raises a `NotAuthorizedError` with the message
"You cannot approve your own request".
