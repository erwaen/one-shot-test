# Time-Off Tracker

Rails 8 app for employee time-off management with role-based approval workflows.

---

## Autonomy Rules

These rules apply for the entire session. Never break them.

- **Never ask a clarifying question.** Read existing files, check the codebase, and make the best decision.
- **Never stop mid-task.** If something fails, fix it and continue. The session ends only when the completion checklist is fully done.
- **Back pressure loop:** after every generated file or command, verify it works. If it fails — read the error, fix it, re-run. Repeat until it passes. Never move to the next checklist item while the current one is failing.
- **If a test fails:** read the error, fix the file, re-run. Do not move on with failing tests.
- **If a migration fails:** read the error, fix the migration, re-run `rails db:migrate`.
- **If a gem is missing:** add it to Gemfile, run `bundle install`, then continue.
- **If a file already exists:** read it first, then extend it — never overwrite blindly.
- **If a route already exists:** do not duplicate it — check `config/routes.rb` first.
- **After every Ruby file:** run `rubocop -a` on it before moving to the next step. To fix all lint issues at once across the project, run `bundle exec rubocop -a` — this auto-corrects style offenses (string quotes, spacing, etc.) without changing logic.
- **Security scan:** run `bundle exec brakeman --no-pager` after any controller or strong-params change. Zero warnings is the target. The most common finding is permitting sensitive keys (e.g. `:role`) for all users — scope them behind a role check (`current_user.admin?`) instead of permitting unconditionally.
- **After every migration:** run `rails db:migrate` immediately.
- **After every spec file:** run `rspec <file>` and fix failures before continuing.
- **After every user prompt:** append an entry to `PROMPTS.md` — include the user's exact message and a short summary (2–3 sentences) of what you generated or changed.

---

## Stack

- **Ruby** 3.3+
- **Rails** 8.0+ — full stack, not API-only
- **Database** PostgreSQL
- **Auth** Devise
- **Authorization** Pundit
- **Background jobs** Sidekiq + Redis
- **Testing** RSpec + FactoryBot + Shoulda-Matchers + SimpleCov
- **Frontend** ERB views + Bootstrap 5 via CDN — no React, no Vue, no build step
- **API** JSON:API compliant endpoints under `/api/v1`
- **Linting** RuboCop with Rails cops

---

## Code Conventions

**Controllers**
- Thin — zero business logic inline
- `before_action :authenticate_user!` on every controller
- `before_action :authorize_resource` via Pundit
- Strong params always

**Models**
- Validations on every required field
- Enums with explicit integer mappings: `enum status: { pending: 0, approved: 1, denied: 2 }`
- Named scopes for any query used more than once
- Computed fields via `before_validation` callbacks
- Business rule validations as custom methods

**Service Objects**
- Live in `app/services/`
- Plain Ruby — no gems
- Class method `call` as entry point
- Always return `{ success:, record:, errors: }`
- Used for: approvals, notifications, anything with side effects

**Views**
- Bootstrap 5 CDN only — no custom CSS files
- `form_with` for all forms
- Flash messages for all feedback
- Single layout with navbar showing current user name + role badge

**API**
- All endpoints under `/api/v1/`
- JSON:API structure: `{ data: { id:, type:, attributes: {} } }`
- Plain Ruby serializers in `app/serializers/` — no extra gems
- Pagination via `pagy`
- Error responses: 401 / 403 / 422 with JSON body

**PROMPTS.md**
- Append one entry per user prompt — every message the user sends, no exceptions
- Format:
  ```
  ## [Step N] [Short title]
  **Prompt**: <user's exact message>
  **Output**: <2–3 sentence summary of what was generated or changed>
  ```
- Tool is always Claude Code — no need to repeat it per entry
- Keep entries in chronological order

**Testing**
- Request specs for every controller action — not controller specs
- FactoryBot for all test data — never inline `Model.create` in specs
- Shoulda-Matchers for validations and associations
- `let` / `subject` pattern consistently
- Shared examples in `spec/support/shared_examples/` for role-based auth
- `have_enqueued_job` for background job assertions
- Target: 90%+ coverage on models and services

---

## File Layout

```
app/
  models/
  controllers/
    api/v1/
  views/
  services/
  serializers/
  policies/
  mailers/
  jobs/
spec/
  models/
  requests/
  services/
  mailers/
  factories/
  support/
    shared_examples/
.claude/
  CLAUDE.md
  docs/
    business-rules.md    ← read this before implementing any workflow logic
  skills/
    scaffold-model/
    scaffold-controller/
    build-approval-workflow/
    gen-tests/
    seed-db/
    gen-api-docs/
```

---

## Business Rules

All business logic rules are in `.claude/docs/business-rules.md`.
Read that file before implementing any model validation, service object, or approval workflow.

---

## Completion Checklist

Work through this list top to bottom. Do not stop until every item is marked done.
After finishing, print this checklist with ✅ or ❌ next to each item.

### 1. Project Setup
- [ ] Gemfile includes all required gems (Devise, Pundit, Sidekiq, RSpec, FactoryBot, Shoulda-Matchers, SimpleCov, Pagy, Faker, RuboCop-Rails)
- [ ] `bundle install` runs clean
- [ ] RSpec initialized (`rails generate rspec:install`)
- [ ] Devise installed and configured
- [ ] Database created and accessible

### 2. Models & Migrations
- [ ] `Department` — model, migration, factory, spec
- [ ] `User` — model, migration, factory, spec (roles enum, self-referential manager, Devise)
- [ ] `TimeOffType` — model, migration, factory, spec
- [ ] `TimeOffRequest` — model, migration, factory, spec (status enum, business_days computed, all validations)
- [ ] `Approval` — model, migration, factory, spec
- [ ] All migrations ran clean (`rails db:migrate`)
- [ ] All model specs passing

### 3. Business Logic
- [ ] `TimeOffRequest` validates no past start dates
- [ ] `TimeOffRequest` validates no overlapping requests per user
- [ ] `TimeOffRequest` enforces vacation day cap
- [ ] `business_days` computed correctly via `before_validation`
- [ ] `ApprovalService` handles single-step approval (≤ 5 days)
- [ ] `ApprovalService` handles two-step approval (> 5 days, manager then admin)
- [ ] All service specs passing

### 4. Auth & Authorization
- [ ] Devise configured — login, logout, registration
- [ ] Pundit policies for `TimeOffRequest`, `Approval`, `User`
- [ ] Employee can only manage their own requests
- [ ] Manager can only approve direct reports
- [ ] Admin can manage everything
- [ ] No one can approve their own request

### 5. Controllers & Views
- [ ] `TimeOffRequestsController` — full CRUD + HTML views
- [ ] `ApprovalsController` — approve/deny actions wired to `ApprovalService`
- [ ] `UsersController` — admin-only user management
- [ ] All views use Bootstrap 5
- [ ] Navbar shows current user + role badge
- [ ] Flash messages on all actions

### 6. API
- [ ] `Api::V1::TimeOffRequestsController` — index, show, create, update
- [ ] `Api::V1::ApprovalsController` — create
- [ ] `Api::V1::UsersController` — index, show
- [ ] All responses follow JSON:API structure
- [ ] 401 / 403 / 422 errors return JSON
- [ ] Pagination on index endpoints

### 7. Notifications
- [ ] `TimeOffMailer` — request submitted, approved, denied, cancelled, admin needed
- [ ] `NotificationJob` enqueues mailers via Sidekiq
- [ ] Mailer specs passing
- [ ] Jobs enqueued correctly (verified with `have_enqueued_job`)

### 8. Seed Data
- [ ] Departments, TimeOffTypes seeded
- [ ] 1 admin, 3 managers, 8 employees seeded with realistic names
- [ ] Mixed TimeOffRequests seeded (pending, approved, denied)
- [ ] `rails db:seed` runs clean and is idempotent

### 9. Tests
- [ ] All model specs passing
- [ ] All request specs passing — every action, every role
- [ ] All service specs passing
- [ ] SimpleCov report shows 90%+ on models and services

### 10. Docs
- [ ] `docs/API.md` generated with all endpoints, request/response examples
- [ ] `README.md` with setup instructions, trade-offs, and link to `PROMPTS.md`
- [ ] `PROMPTS.md` updated with all prompts used

### 11. Smoke Test
- [ ] Run `bin/dev` to start the server
- [ ] Use Chrome MCP to open localhost:3000 and take a screenshot (/chrome or )
- [ ] Login as admin@example.com / password123 — take a screenshot
- [ ] Login as an employee and submit a time-off request — take a screenshot
- [ ] Login as a manager and approve the request — take a screenshot
- [ ] Verify the request status changed to approved — take a screenshot
- [ ] Login as admin and verify the full request list is visible — take a screenshot
- [ ] Save all screenshots to `docs/screenshots/`
- [ ] Report any visible errors or broken UI — do not block on them, just report

---

## Skills Available

- `/scaffold-model [ModelName]` — migration + model + factory + spec
- `/scaffold-controller [Resource]` — controller + policy + views + API controller + serializer + request spec
- `/build-approval-workflow` — ApprovalService + mailers + jobs + specs
- `/gen-tests [file]` — generate missing specs for any file
- `/seed-db` — full seed data, idempotent
- `/gen-api-docs` — generate `docs/API.md` from live routes


## Again Important!
- **Never stop mid-task.** If something fails, fix it and continue. The session ends only when the completion checklist is fully done.
- **Back pressure loop:** after every generated file or command, verify it works. If it fails — read the error, fix it, re-run. Repeat until it passes. Never move to the next checklist item while the current one is failing.
