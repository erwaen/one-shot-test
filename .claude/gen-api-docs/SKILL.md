---
name: gen-api-docs
description: Generate API documentation in Markdown from existing routes and controllers. Use after all API controllers are built.
allowed-tools: Bash(bundle *) Bash(rails *) Read Write
---

Generate complete API documentation for the time-off tracking system.

## Steps

### 1. Read live routes
```bash
bundle exec rails routes | grep "api/v1"
```

Also read every file in `app/controllers/api/v1/` and `app/serializers/`.

### 2. Write docs/API.md

```markdown
# Time-Off Tracker API

Base URL: `/api/v1`
Authentication: Devise session cookie
Content-Type: `application/json`

## Endpoints

### [Resource Name]
#### GET /api/v1/resource
...
```

For every endpoint include:
- Method + path
- Description + required role
- Query params (filters, pagination)
- Request body JSON example (for POST/PATCH)
- Success response JSON:API example
- Error responses (401 / 403 / 422) with example body

### 3. Checklist output
- [ ] All `/api/v1` routes documented
- [ ] Request + response examples for every endpoint
- [ ] Error responses documented
- [ ] Saved to `docs/API.md`
