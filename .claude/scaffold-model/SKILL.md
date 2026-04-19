---
name: scaffold-model
description: Scaffold a complete Rails model with migration, validations, associations, scopes, and RSpec model spec. Use when creating any new ActiveRecord model.
allowed-tools: Bash(bundle *) Bash(rails *) Bash(rspec *) Bash(rubocop *) Read Write
---

Scaffold a production-ready Rails model for: $ARGUMENTS

Read all existing models in `app/models/` before starting to match conventions and check associations.
If `.claude/docs/business-rules.md` exists, read it before adding validations.

## Steps — complete ALL before stopping

### 1. Migration
Create `db/migrate/TIMESTAMP_create_<table>.rb`:
- Correct PostgreSQL column types (`bigint` for FKs, `date` for date fields, not `datetime`)
- `null: false` on every required column
- `default:` where it makes sense (e.g. `status: 0`)
- Index on every foreign key
- Unique index where uniqueness is validated
- No raw SQL — use Rails migration DSL only

### 2. Model file
Create `app/models/<name>.rb`:
- All associations (`belongs_to`, `has_many`) consistent with other models
- Enums with explicit integer mappings: `enum status: { pending: 0, approved: 1, denied: 2 }`
- `validates` for every not-null column
- Custom validation methods for any business rules that belong to this model
- Named scopes for common queries: `scope :pending, -> { where(status: :pending) }`
- `before_validation` callbacks for computed fields (e.g. `business_days`)
- No business logic in controllers — it belongs here or in a service object

### 3. Factory
Create `spec/factories/<name>s.rb`:
- Valid default factory that passes all validations
- Traits for each enum value: `trait :approved { status: :approved }`
- Use `association` for `belongs_to`, never hardcoded IDs
- Use `Faker` for realistic string/name fields

### 4. RSpec model spec
Create `spec/models/<name>_spec.rb`:
```ruby
RSpec.describe ModelName, type: :model do
  subject { build(:model_name) }

  describe 'associations' do
    it { should belong_to(:user) }
  end

  describe 'validations' do
    it { should validate_presence_of(:start_date) }
  end

  describe 'scopes' do
    describe '.pending' do
      it 'includes pending records'
      it 'excludes non-pending records'
    end
  end

  describe '#computed_method' do
    # test computed fields and custom methods
  end
end
```

### 5. Seed entry
Append a realistic seed block to `db/seeds.rb` for this model.
Use `find_or_create_by!` so seeds are idempotent.

### 6. Run and fix
```bash
bundle exec rails db:migrate
bundle exec rspec spec/models/<name>_spec.rb
bundle exec rubocop app/models/<name>.rb spec/models/<name>_spec.rb spec/factories/<name>s.rb -a
```
If anything fails: read the error, fix it, re-run. Do not move on until all pass.

### 7. Checklist output
- [ ] Migration created and ran clean
- [ ] Model with associations, validations, enums, scopes
- [ ] FactoryBot factory with traits
- [ ] RSpec spec — all examples passing
- [ ] RuboCop — no offenses
- [ ] Seeds updated
