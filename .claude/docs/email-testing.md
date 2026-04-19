# Email Testing in Development

## How it works

Emails in this app are sent via **ActionMailer** + **Active Job** + **Sidekiq**. In development:

- `config.active_job.queue_adapter = :sidekiq` — jobs are enqueued and processed by a Sidekiq worker
- `config.action_mailer.delivery_method = :letter_opener` — emails are written to `tmp/letter_opener/` as HTML files
- **`bin/dev`** starts all three processes together: Rails server, Sidekiq worker, and Redis

Start everything with a single command:

```bash
bin/dev
```

Emails fire a moment after the triggering action (async, via Sidekiq).

## Triggering emails

| Action | Mailer method | Who receives it |
|---|---|---|
| Submit a time-off request | `TimeOffMailer#request_submitted` | Employee (confirmation) |
| Manager approves | `TimeOffMailer#request_approved` | Employee |
| Manager denies | `TimeOffMailer#request_denied` | Employee |
| Admin approval needed (>5 days) | `TimeOffMailer#admin_approval_needed` | All admins |
| Employee cancels | `TimeOffMailer#request_cancelled` | Employee |

## Viewing sent emails

Emails land in `tmp/letter_opener/`. Each delivery creates a timestamped subdirectory with `rich.html`.

```bash
# List all captured emails (newest first)
ls -lt tmp/letter_opener/

# Open the most recent email in default browser
open tmp/letter_opener/$(ls -t tmp/letter_opener/ | head -1)/rich.html
```

## Testing end-to-end

1. Start the server: `bin/rails server`
2. Sign in as an employee (e.g. `emma@example.com` / `password123`)
3. Submit a new time-off request
4. Check `tmp/letter_opener/` — a `rich.html` file should appear
5. Open it: `open tmp/letter_opener/$(ls -t tmp/letter_opener/ | head -1)/rich.html`

For two-step approval (requests > 5 days):
1. Submit as employee
2. Sign in as the employee's manager and approve
3. Sign in as admin and approve
4. Each step fires a different mailer — verify all three emails appear in `tmp/letter_opener/`

## Clearing captured emails

```bash
rm -rf tmp/letter_opener/*
```

## Mailer specs

Mailer specs live in `spec/mailers/`. Run them with:

```bash
bundle exec rspec spec/mailers/
```

Jobs are tested with `have_enqueued_job` in request specs — see `spec/requests/time_off_requests_spec.rb` for examples.

## Troubleshooting

| Symptom | Likely cause | Fix |
|---|---|---|
| No email in `tmp/letter_opener/` | Sidekiq worker not running | Use `bin/dev` (not `rails server` alone) |
| No email in `tmp/letter_opener/` | Redis not running | `bin/dev` starts Redis; or `redis-server` manually |
| `letter_opener` not found | Gem not installed | `bundle install` |
| Email sent but no browser tab | Chrome blocked file:// redirect | Open manually with `open tmp/letter_opener/…/rich.html` |
