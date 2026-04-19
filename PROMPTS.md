# PROMPTS.md — Development Prompt Log

All prompts used during development, in chronological order.
Tool: Claude Code (claude-sonnet-4-6)

---

## [Step 1] Setup .claude folder and skills

**Prompt**:
```
Help me set up the `.claude/` folder for a Rails 8 time-off tracking system so Claude Code can build the whole app autonomously, from one prompt, back pressure on errors, doesn't stop until the checklist is done.

The app needs employee management with roles (employee, manager, admin), time-off requests with approval workflows, email notifications via background jobs, Rails views with Bootstrap 5, and JSON:API endpoints.

I want a `CLAUDE.md` with a completion checklist and autonomy rules. Create the following skills:

scaffold-model:  for creating a new model, generates migration, model with validations and scopes, FactoryBot factory with traits, and RSpec model spec

scaffold-controller: for adding a new resource, generates HTML controller with Pundit, ERB views with Bootstrap 5, API controller under `/api/v1` with serializer, and request spec for every action and role

build-approval-workflow: run after all models exist, builds ApprovalService with single and two-step logic, mailers, NotificationJob via Sidekiq, and full specs

gen-tests: for filling coverage gaps, generates RSpec specs covering validations, scopes, authorization per role, enqueued jobs, endpoints, model test, and business logic.
seed-db: run after all migrations are up, reads actual models first then generates realistic data for all roles and mixed request statuses, idempotent
gen-api-docs: run at the end, reads live routes and writes 'docs/API.md' with request and response examples for every endpoint

Stack and conventions:
Auth: Devise

Authorization Pundit,  thin controllers, no business logic inline

Background jobs: Sidekiq + ActiveJob

Testing: RSpec + FactoryBot + Shoulda-Matchers + SimpleCov, request specs only, 90%+ coverage on models and services

Frontend: ERB views + Bootstrap 5 via CDN, no build step. No react neither Vue

API: JSON:API compliant under /api/v1, plain Ruby serializers, Pagy for pagination
Database: PostgreSQL
Linting: RuboCop with Rails cops
Service objects: plain Ruby in app/services/, 'call' class method, always return a result hash

Business rules will go in .claude/docs/business-rules.md separately. But that I will define it later. So do not create it yet.
```

**Output**: Created the full `.claude/` folder structure with `CLAUDE.md` (autonomy rules, stack, conventions, completion checklist), and six skill files: `scaffold-model`, `scaffold-controller`, `build-approval-workflow`, `gen-tests`, `seed-db`, `gen-api-docs`.

---

## [Step 2] Write business rules doc

**Prompt**:
```
Can you write `.claude/docs/business-rules.md` for me? Two sections.
First section is the core rules from the following spec: no time off in the past, flag overlapping requests, annual vacation day limits, approval rules vary by duration, manager hierarchy validation.
Second section add these extra validations: denied and cancelled requests free up the dates, only pending and approved block a range. Vacation cap is 20 days default but admins can override per employee. Requests over 5 days need manager approval first then admin. If the manager is on vacation it goes straight to admin. Employees can cancel an approved request up to 10 days before it starts. Nobody can approve their own request.
```

**Output**: Created `.claude/docs/business-rules.md` with two sections — core rules from the spec and extended validations — covering date blocking logic, vacation caps, two-step approval flow, manager escalation, cancellation window, and self-approval prevention.

---
