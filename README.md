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

Two options: **Docker** (no local dependencies needed) or **native** (Ruby + PostgreSQL + Redis installed locally).

---

### Option A — Docker (recommended)

#### Prerequisites

- [Docker Desktop](https://www.docker.com/products/docker-desktop/) (or Docker + Docker Compose v2)

#### Start everything

```bash
docker compose up --build
```

This builds the app image and starts four services: `postgres`, `redis`, `web` (Rails on port 3000), and `worker` (Sidekiq). The first boot seeds the database automatically.

Open `http://localhost:3000`.

#### Reset the database

```bash
docker compose down -v          # removes containers and volumes
docker compose up --build       # fresh start, re-seeds automatically
```

#### Run tests inside Docker

```bash
docker compose run --rm --entrypoint="" \
  -e RAILS_ENV=test \
  -e DATABASE_URL=postgres://time_off:password@postgres:5432/time_off_tracker_test \
  web bash -c "bundle exec rails db:create db:schema:load 2>/dev/null; bundle exec rspec"
```

---

### Option B — Native

#### Prerequisites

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

AI-assisted coding proved most valuable for boilerplate generation and repetitive tasks. The `/scaffold-model` skill generated all five models, migrations, factories, and model specs in a single pass, eliminating hours of repetitive typing. Similarly, the `/gen-tests` skill generated request specs for every controller action across all three roles in one shot. This worked very well. The `/seed-db` skill produced  seed wiht the right amount of data covering all roles and departments. The API controllers, serializers, and HTML views followed strict conventions that AI could implement consistently without style drift. In contrast, the work that required the most manual focus and iteration included the `ApprovalService` two-step logic, the manager-on-vacation escalation edge case, the cancellation window validation, and the Pundit scope for the manager role. these architectural decisions and business logic details needed careful reading and multiple back-pressure loops to get right.

---

## Trade-offs Due to Time Constraints

- **Claude Code subscription limit** — as mentioned in the agentic section, I attempted the full build twice (once without Chrome MCP, once with it), which consumed tokens quickly and I had to wait 5 hours before trying again.

- **One-shot constraint** — for building a complete project from requirements with AI, the approach is more than sufficient. I think the biggest trade-off was the "one-shot" requirement itself, and that is exactly what I tried to demonstrate here. In a real project, I would spend 10–20 minutes writing down everything I have in mind, put it into `CLAUDE.md`, and then iterate over time. Adding more instructions to the `.claude/` folder to make the agent increasingly autonomous throughout the project's life. At the beginning it was hard to anticipate every edge case where the agent might get stuck or make a wrong decision, so I had to add more autonomy rules to prevent it from stopping. But I learned a lot through the process.

---

## Future Improvements

- **JWT authentication for the API**: replace HTTP Basic Auth with short-lived JWT tokens and a refresh token flow.
- **Swagger/OpenAPI spec**:  add `rswag` so the API is self-documenting and testable via a browser UI.
- **Manager notification emails**: Currently, only employees and admins receive emails. Managers should be notified when a direct report submits a new request. Based on the project requirements, only employee notifications were explicitly required — the admin notification was an extra decision made during implementation.
- **Calendar view (UX)** — a big monthly calendar showing approved/pending time-off across the team would make scheduling conflicts immediately visible.
- **Delegation** — allow a manager to temporarily delegate approval authority to another manager if they are on vacation, instead of always escalating to admin.
- **Slack / webhook notifications** — as an alternative or complement to email, push notifications to a Slack channel when a request needs action.
- **Rate limiting on the API**. 
- **Docker Compose setup** — containerize the app, Sidekiq, Redis, and PostgreSQL so the dev environment can be started with a single `docker compose up`.
- **Remove Checklist from CLAUDE.md**


---

## All Prompts Used During Development

See [`PROMPTS.md`](PROMPTS.md) for the full development prompt log — every prompt is recorded in chronological order with a summary of what was generated or changed. The output is a summary.

---

## Agentic "One-Shot" Development with Back Pressure

I started by writing a prompt based on the given project requirements to set up the Claude configuration, explaining the project scope, putting the checklist in [`CLAUDE.md`](.claude/CLAUDE.md), how Claude should move around the project, and that it should verify everything it generates. I also guided it through generating different skills that it could use, for example when creating a new model or controller. You can see this on the first prompt in [`PROMPTS.md`](PROMPTS.md).

Then, because the setup should be independent of the business logic, I decided to incorporate the business rules later as a second prompt. The whole Claude setup already knew it had to work independently and retry until problems are fixed. I also wanted to think through the extra business logic separately before handing it to the agent. This second prompt is also in PROMPTS.md.

Third, I ran the fully autonomous build command (third prompt in PROMPTS.md) so the agent could go on its own. At first the agent finished in 22 minutes, but I had forgotten to give it the Chrome MCP, so it didn't test the UI part and there was an error with a Devise controller. On the second try it took 40 minutes and produced screenshots of all the flows. It looks like it covered all the cases and the application works end to end. There are still some minor UI inconsistencies. for example, when a manager accepts an employee's time-off request, the approve button should disappear and only the cancel button should remain.

Lastly, I made small follow-up changes that you can see in the rest of the prompts, modernizing the UI to my preference (see `.claude/skills/design/SKILL.md`), adding `letter_opener` so I can see email previews in the browser, setting up `bin/dev` so everything starts with a single command, and creating a README template.

For a second example of agentic behavior, the UI redesign prompt also ran fully autonomously — the agent iterated through all views, took screenshots, and adjusted until it looked consistent. This suggests that for future large features, the same one-shot approach would work well, as long as the feature is well-specified in `CLAUDE.md` with its own checklist.

Something I regret not including was an instruction allowing the agent to create its own skills and rewrite CLAUDE.md as new things are implemented. That way, once everything is done, it could expand on what was built and add extra features or edge cases by generating a new checklist autonomously. Also, due to my Claude Code Plus subscription limits, I didn't get to explore multi-agent setups.
