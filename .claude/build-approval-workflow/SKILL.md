---
name: build-approval-workflow
description: Build the complete approval workflow — state machine, ApprovalService, mailers, background jobs, and specs. Invoke after all models are scaffolded.
allowed-tools: Bash(bundle *) Bash(rails *) Bash(rspec *) Bash(rubocop *) Read Write
---

Build the complete approval workflow for the time-off tracking system.

Read `.claude/docs/business-rules.md` and all models in `app/models/` before starting.

## Steps — complete ALL before stopping

### 1. State machine on TimeOffRequest
Add to `app/models/time_off_request.rb`:
- Valid transitions: `pending → approved`, `pending → denied`, `pending|approved → cancelled`
- Guard methods: `approvable_by?(user)`, `deniable_by?(user)`, `cancellable_by?(user)`
- These methods enforce authorization rules — manager only for direct reports, admin for all, no self-approval
- Raise a custom `InvalidTransition` error class for illegal transitions

### 2. ApprovalService
Create `app/services/approval_service.rb`:
```ruby
class ApprovalService
  def self.call(request:, approver:, action:, note: nil)
    new(request:, approver:, action:, note:).call
  end

  def call
    # 1. validate transition is allowed for this approver
    # 2. create Approval record
    # 3. update TimeOffRequest status (or keep pending if two-step needed)
    # 4. enqueue NotificationJob
    # 5. return { success:, request:, errors: }
  end
end
```

Two-step logic:
- `business_days <= 5` and approver is manager → approved immediately
- `business_days > 5` and approver is manager → Approval record created, status stays pending, admin notified
- `business_days > 5` and approver is admin (second step) → approved
- Denied by anyone → denied immediately

### 3. Mailers
Create `app/mailers/time_off_mailer.rb`:
- `request_submitted(request)` → to manager
- `request_approved(request)` → to employee
- `request_denied(request, note:)` → to employee
- `admin_approval_needed(request)` → to all admins
- `request_cancelled(request)` → to manager

Create `app/views/time_off_mailer/` — plain `.text.erb` views only.

### 4. NotificationJob
Create `app/jobs/notification_job.rb`:
```ruby
class NotificationJob < ApplicationJob
  queue_as :notifications

  def perform(mailer_action, request_id, **kwargs)
    request = TimeOffRequest.find(request_id)
    TimeOffMailer.public_send(mailer_action, request, **kwargs).deliver_now
  end
end
```

Enqueue from `ApprovalService` using `NotificationJob.perform_later(...)`.

### 5. Specs

`spec/services/approval_service_spec.rb`:
- Every valid transition for each role
- Invalid transitions raise errors
- Two-step flow for requests > 5 days
- Approval records created correctly
- Jobs enqueued with `have_enqueued_job`

`spec/mailers/time_off_mailer_spec.rb`:
- Each mailer sends to the correct recipient
- Subject line and body content assertions

### 6. Run and fix
```bash
bundle exec rspec spec/services/ spec/mailers/
bundle exec rubocop app/services/ app/jobs/ app/mailers/ -a
```
Fix all failures before finishing.

### 7. Checklist output
- [ ] State machine methods on TimeOffRequest
- [ ] ApprovalService with two-step logic
- [ ] NotificationJob enqueuing correctly
- [ ] All 5 mailer methods with text views
- [ ] Service spec — all examples passing
- [ ] Mailer spec — all examples passing
- [ ] RuboCop — no offenses
