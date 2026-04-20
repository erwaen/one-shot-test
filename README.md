# Time Off Tracker

A Rails 8 application for employee time-off management with role-based approval workflows.

## Stack

- **Ruby** 3.4+, **Rails** 8.0+
- **Database** PostgreSQL
- **Auth** Devise
- **Authorization** Pundit
- **Background jobs** Sidekiq + Redis
- **Testing** RSpec + FactoryBot + Shoulda-Matchers + SimpleCov (91%+ coverage)
- **Frontend** ERB + Bootstrap 5 CDN
- **API** JSON:API under `/api/v1`
- **Pagination** Pagy

---

## Setup

### Prerequisites

- Ruby 3.4+
- PostgreSQL running locally
- Redis running locally (or started via `bin/dev`)

### Install

```bash
# Clone the repo and install gems
bundle install
```

### Database

```bash
# Create the database and load the schema
bundle exec rails db:create db:schema:load

# Seed with departments, time-off types, and sample users
bundle exec rails db:seed
```

To reset from scratch at any point:

```bash
bundle exec rails db:drop db:create db:schema:load db:seed
```

### Start the app

`bin/dev` starts all three processes together via foreman:

```bash
bin/dev
```

This runs:
- **web** — `rails server` on port 3000
- **worker** — Sidekiq processing `default` and `mailers` queues
- **redis** — `redis-server`

Open `http://localhost:3000`.

### Test credentials (after seeding)

| Role | Email | Password |
|---|---|---|
| Admin | admin@example.com | password123 |
| Manager | alice.manager@example.com | password123 |
| Employee | david@example.com | password123 |

All seeded users share the same password.

### Run the test suite

```bash
bundle exec rspec
```

Coverage report is written to `coverage/index.html`. Target: 90%+.

### Lint

```bash
bundle exec rubocop
```

---

## .claude Folder Structure

This project uses a `.claude/` directory to give Claude Code the context it needs to build and extend the app autonomously in a single session.

```
.claude/
├── CLAUDE.md                        # Main instruction file: autonomy rules, stack, code
│                                    # conventions, completion checklist, and available skills
│
├── settings.json                    # Claude Code project settings
│
├── docs/
│   ├── business-rules.md            # All domain logic: approval flows, date rules,
│   │                                # vacation caps, cancellation windows
│   └── email-testing.md             # How letter_opener + Sidekiq works in dev,
│                                    # how to trigger and verify each email type
│
└── skills/
    ├── scaffold-model/SKILL.md      # Generate migration + model + factory + spec
    ├── scaffold-controller/SKILL.md # Generate controller + policy + views + API + spec
    ├── build-approval-workflow/     # ApprovalService + mailers + jobs + specs
    │   SKILL.md
    ├── seed-db/SKILL.md             # Full idempotent seed data
    ├── gen-tests/SKILL.md           # Generate missing specs for any file
    ├── gen-api-docs/SKILL.md        # Generate docs/API.md from live routes
    ├── design/SKILL.md              # Redesign all views with Bootstrap 5 + screenshots
    └── test-emails/SKILL.md         # Drive end-to-end email verification with Chrome
```

Skills are invoked as slash commands in Claude Code (e.g. `/scaffold-model Department`). Each skill file defines its own steps, rules, and back-pressure loop so Claude can execute it autonomously without clarifying questions.

---

## Where AI-Assisted Coding Was Most Useful

---

## Trade-offs Due to Time Constraints

---

## Future Improvements

---

## All Prompts Used During Development

See [`PROMPTS.md`](PROMPTS.md) for the full development prompt log — every prompt is recorded in chronological order with a summary of what was generated or changed.

---

## Agentic "One-Shot" Development with Back Pressure

---
