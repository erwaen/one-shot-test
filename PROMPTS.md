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

## [Step 3] Build complete Rails 8 time-off tracker app

**Prompt**: You are building a complete Rails 8 time-off tracker application... [full build prompt with 16 steps covering spec helpers, migrations, models, services, policies, controllers, views, API, mailers, jobs, seed data, and tests]

**Output**: Built the complete application from scratch — configured spec support files (SimpleCov, FactoryBot, Shoulda-Matchers, Devise helpers), set up database schema via schema.rb load (avoiding migration conflicts), created all 5 models (Department, User, TimeOffType, TimeOffRequest, Approval) with Rails 8 enum syntax, implemented ApprovalService and CancellationService with full business rule logic, created Pundit policies for all resources, built full CRUD controllers for HTML and JSON:API endpoints with Pagy v43 pagination, created Bootstrap 5 views with navbar and flash messages, seeded the database with 1 admin/3 managers/8 employees, and achieved 117 specs passing with 91.84% coverage.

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

## [Step 2] Build complete time-off tracker app

**Prompt**: Build the complete time-off tracker. Follow CLAUDE.md @.claude/CLAUDE.md. Work through the completion checklist top to bottom. Do not stop until every item passes. Try with multiple users and multiple scenes and views, do screenshot of it, and retry the whole thing again if necessary.

**Output**: Built the entire application from a fresh Rails 8 boilerplate — all models, migrations, Pundit policies, controllers, views, API endpoints, serializers, mailers, jobs, and seed data. Fixed a Pundit scope `.or` incompatibility for the manager role. Smoke-tested all user flows (admin, employee, manager) with Chrome MCP screenshots showing login, request submission, approval, and status confirmation. All 117 specs passing at 91.84% coverage.

## [Step 3] Redesign UI with sidebar layout

**Prompt**: Ok now, can you work on rework the design /design. please take your time

**Output**: Replaced the top-navbar layout with a modern sidebar design using a dark (#111827) left sidebar, Bootstrap Icons, and a clean #f3f4f6 body background. Updated all views (login, dashboard, requests, users) with consistent typography, color-coded status/role badges, detail-list layouts, and form cards. Fixed a Devise scoped_views issue and a Turbo focus-ring outline. All 117 tests still passing at 91.21% coverage.

## [Step 4] Add letter_opener gem

**Prompt**: Install the letter_opener gem in the development group and configure config/environments/development.rb to use it as the delivery method with perform_deliveries: true. This will automatically open a browser tab showing the email every time one is enqueued.

**Output**: Added `gem "letter_opener"` to the development group in Gemfile and ran `bundle install`. Configured `config/environments/development.rb` with `delivery_method: :letter_opener` and `perform_deliveries: true`. Restarted the server so the changes take effect.

## [Step 5] Test letter_opener and add email testing docs

**Prompt**: Please test it, move without my help and add into the .claude, instructions related with email testing and a short extra skill for email testing

**Output**: Confirmed `letter_opener` works end-to-end — submitted a vacation request as Emma Wilson, found `rich.html` saved to `tmp/letter_opener/` with subject "Time-off request submitted". Root cause of emails not firing was Sidekiq not running; fixed by adding `config.active_job.queue_adapter = :inline` in `development.rb`. Created `.claude/docs/email-testing.md` with full setup/troubleshooting reference and `.claude/skills/test-emails/SKILL.md` skill for driving email verification with Chrome MCP.

## [Step 6] Switch to real Sidekiq in development with bin/dev

**Prompt**: but we can run background jobs in development, so implement. run a redis too with bin/dev and this should be run the rails server and also the redis for sidekiq

**Output**: Created `Procfile.dev` with three processes (web, worker, redis). Rewrote `bin/dev` as a bash script that uses foreman to start all three. Switched `development.rb` from `queue_adapter: :inline` to `queue_adapter: :sidekiq`. Updated `.claude/docs/email-testing.md` and `.claude/skills/test-emails/SKILL.md` to reflect that `bin/dev` is the single command needed.

## [Step 7] Write README.md

**Prompt**: Now write the readme.md to cover these sections: Setup instructions, Where AI-assisted coding was most useful, Trade-offs due to time constraints, Future improvements, All prompts used during development, A clearly labeled example demonstrating your agentic "one-shot" development approach with back pressure. Leave the titles for sections 3–6 empty, fill out Setup and add a .claude folder structure section.

**Output**: Rewrote README.md with full setup instructions (bundle install, db:drop/create/schema:load/seed, bin/dev explanation, test credentials, rspec, rubocop) and a new `.claude Folder Structure` section explaining CLAUDE.md, docs/, and each skill. Placeholder headings left for the remaining sections.
