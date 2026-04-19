---
name: seed-db
description: Generate and run complete seed data for the entire application. Use after all models and migrations are in place.
allowed-tools: Bash(bundle *) Bash(rails *) Read Write
---

Generate and run complete seed data for the time-off tracking system.

Read all models in `app/models/` before writing seeds.

## Steps

### 1. Write db/seeds.rb

Seed in this exact order (respects FK dependencies):

**Departments** — 5 realistic ones: Engineering, Product, Design, People Ops, Finance

**TimeOffTypes** — exactly these 3:
```ruby
TimeOffType.find_or_create_by!(code: 'vacation')  { |t| t.name = 'Vacation';    t.color = '#4CAF50' }
TimeOffType.find_or_create_by!(code: 'sick_leave') { |t| t.name = 'Sick Leave'; t.color = '#F44336' }
TimeOffType.find_or_create_by!(code: 'personal')   { |t| t.name = 'Personal';   t.color = '#2196F3' }
```

**Users**:
- 1 Admin: `admin@example.com` / `password123`
- 3 Managers: one each for Engineering, Product, Design — realistic names
- 8 Employees: 2–3 per department, each assigned a manager
- All passwords: `password123`

**TimeOffRequests** — realistic variety:
- Some `pending` (upcoming dates — for approval flow demo)
- Some `approved` (past dates — for history view)
- Some `denied`
- At least one request > 5 business days (tests two-step approval)
- No pending requests with past start dates (violates business rules)

**Approvals** — create records matching every approved/denied request above.

### 2. Idempotent pattern
Wrap everything in a transaction:
```ruby
ActiveRecord::Base.transaction do
  # ...
end
```
Use `find_or_create_by!` throughout — safe to run `db:seed` multiple times.

### 3. Run
```bash
bundle exec rails db:seed
```
If it fails: read the error, fix seeds.rb, re-run.

### 4. Verify
```bash
bundle exec rails runner "
  puts \"Departments: #{Department.count}\"
  puts \"Users: #{User.count}\"
  puts \"TimeOffRequests: #{TimeOffRequest.count}\"
  puts \"Approvals: #{Approval.count}\"
"
```

### 5. Checklist output
- [ ] Departments seeded (5)
- [ ] TimeOffTypes seeded (3)
- [ ] Users: 1 admin, 3 managers, 8 employees
- [ ] TimeOffRequests with mixed statuses
- [ ] Approvals matching approved/denied requests
- [ ] `rails db:seed` runs clean
- [ ] Counts verified

## Rules
- Never hardcode IDs — use variables: `eng = Department.find_by!(name: 'Engineering')`
- Print progress before each section: `puts "Seeding users..."`
- Seeds must be idempotent
