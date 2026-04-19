---
name: scaffold-controller
description: Scaffold a Rails controller with HTML views, Pundit authorization, JSON:API endpoint, serializer, and RSpec request specs. Use when adding a new resource.
allowed-tools: Bash(bundle *) Bash(rails *) Bash(rspec *) Bash(rubocop *) Read Write
---

Scaffold a complete controller + views + API endpoint + request spec for: $ARGUMENTS

Read `app/controllers/application_controller.rb` and existing controllers before starting.
Read `config/routes.rb` before adding routes — never duplicate.

## Steps — complete ALL before stopping

### 1. HTML Controller
Create `app/controllers/<resources>_controller.rb`:
- Inherit from `ApplicationController`
- `before_action :authenticate_user!`
- `before_action :set_resource, only: [:show, :edit, :update, :destroy]`
- `before_action :authorize_resource` via Pundit
- Only the RESTful actions that make sense for this resource
- Thin — no business logic, no `.where()` calls
- Flash messages: `flash[:notice]` success, `flash[:alert]` errors
- Redirect or render appropriately on success/failure

### 2. Pundit Policy
Create `app/policies/<resource>_policy.rb`:
- Inherit from `ApplicationPolicy`
- Implement: `index?`, `show?`, `create?`, `update?`, `destroy?`
- Follow role rules: employee owns their own, manager owns direct reports, admin owns all
- Include a `Scope` class for `index` queries

### 3. ERB Views
Create `app/views/<resources>/`:
- `index.html.erb` — Bootstrap table, action buttons
- `show.html.erb` — detail card with status badge
- `new.html.erb` / `edit.html.erb` — render the form partial
- `_form.html.erb` — shared form using `form_with`, Bootstrap form classes
- Status badges using Bootstrap `badge` classes
- All pages link back sensibly (breadcrumb or back link)

### 4. API Controller
Create `app/controllers/api/v1/<resources>_controller.rb`:
- Inherit from `Api::V1::BaseController`
- JSON:API responses: `{ data: { id:, type:, attributes: {} } }`
- Pundit authorization on every action
- Index: paginated via `pagy`, include `meta: { total: }` in response
- Errors: render 401 / 403 / 422 with `{ errors: [] }` JSON body

### 5. Serializer
Create `app/serializers/<resource>_serializer.rb`:
- Plain Ruby class, no gems
- `def as_json` returns the JSON:API attributes hash
- Only expose fields the API consumer needs

### 6. Routes
Add to `config/routes.rb`:
- HTML: `resources :<resource>`
- API: inside `namespace :api do namespace :v1 do`
- Read the file first — do not duplicate existing routes

### 7. Request Spec
Create `spec/requests/<resources>_spec.rb`:
- Test every action for each role: employee, manager, admin
- Use `sign_in user` (Devise test helpers)
- Use FactoryBot — no inline record creation
- Assert `response.status` explicitly
- Test 403 when role is not allowed
- For JSON endpoints: assert JSON:API response structure

### 8. Run and fix
```bash
bundle exec rspec spec/requests/<resource>_spec.rb
bundle exec rubocop app/controllers/ app/policies/ app/serializers/ -a
```
Fix all failures before finishing.

### 9. Checklist output
- [ ] HTML controller with Pundit authorization
- [ ] Pundit policy with Scope
- [ ] ERB views (index, show, new, edit, _form)
- [ ] API controller under api/v1
- [ ] Serializer
- [ ] Routes added (no duplicates)
- [ ] Request spec — all examples passing
- [ ] RuboCop — no offenses
