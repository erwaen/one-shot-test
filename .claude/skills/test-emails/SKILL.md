# Skill: test-emails

Verify that ActionMailer + letter_opener is working end-to-end in development.

Read `.claude/docs/email-testing.md` for full context before starting.

## Steps

### 1. Confirm configuration

Check that `config/environments/development.rb` has:
- `config.active_job.queue_adapter = :sidekiq`
- `config.action_mailer.delivery_method = :letter_opener`
- `config.action_mailer.perform_deliveries = true`

Start all processes with:
```bash
bin/dev
```
This runs Rails, Sidekiq, and Redis together via `Procfile.dev`.

### 2. Clear old captures

```bash
rm -rf tmp/letter_opener/*
```

### 3. Trigger each email type

Use Chrome MCP to drive the browser. Seed credentials: `password123` for all users.

| Email | How to trigger |
|---|---|
| `request_submitted` | Sign in as employee, submit a new request |
| `request_approved` | Sign in as manager, approve a pending request |
| `request_denied` | Sign in as manager, deny a pending request |
| `admin_approval_needed` | Submit a request > 5 days (triggers on submit) |
| `request_cancelled` | Sign in as employee, cancel an approved request |

### 4. Verify captures

After each action:

```bash
ls -lt tmp/letter_opener/
```

A new timestamped directory should appear. Open the email:

```bash
open tmp/letter_opener/$(ls -t tmp/letter_opener/ | head -1)/rich.html
```

Take a screenshot with Chrome MCP and save to `docs/screenshots/email_<type>.png`.

### 5. Report

List each email type with pass/fail:
- ✅ `request_submitted` — opened in browser
- ✅ `request_approved` — opened in browser
- etc.

If any email is missing, check the Rails server log for `Delivered mail` or errors.
