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
- **Pagination** Pagy v43

## Setup

```bash
# Install dependencies
bundle install

# Setup database
bundle exec rails db:create db:schema:load db:seed

# Start Redis (required for Sidekiq)
redis-server

# Start the app
bin/dev
```

## Test Credentials (after seeding)

| Role | Email | Password |
|------|-------|----------|
| Admin | admin@example.com | password123 |
| Manager | alice.manager@example.com | password123 |
| Employee | david@example.com | password123 |

## Running Tests

```bash
bundle exec rspec
```

Coverage report is generated in `coverage/` directory. Target: 90%+.

## Business Rules

See `.claude/docs/business-rules.md` for detailed business logic documentation.

Key rules:
- No past start dates on requests
- Overlapping requests blocked per user
- 20-day annual vacation cap (admin-configurable)
- Requests ≤ 5 days: single-step (manager) approval
- Requests > 5 days: two-step (manager → admin) approval
- Manager on vacation: escalated directly to admin
- Employee can cancel approved request only if 10+ days before start

## API

See `docs/API.md` for full API documentation.

API uses HTTP Basic Auth: `Authorization: Basic base64(email:password)`

## Trade-offs

1. **Pagy v43**: The Pagy gem at v43 uses a completely different API from earlier versions (`@pagy.series_nav(:bootstrap)` vs `pagy_bootstrap_nav(@pagy)`). The controllers use `include Pagy::Method` and call `pagy(:offset, collection)`.

2. **API Auth**: Used HTTP Basic Auth for simplicity. In production, token-based auth (JWT) would be preferred.

3. **Schema over Migrations**: Used `db:schema:load` because the project had orphaned migration records from a previous iteration. The schema is authoritative.

4. **SimpleCov coverage**: Targets 90% overall. Some edge cases in Pundit policies and the `Application Policy` base class show as uncovered because they're defaults rarely reached in tests.

## Prompts Log

See `PROMPTS.md` for the full development prompt log.
