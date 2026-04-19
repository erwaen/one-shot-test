# API Documentation

All endpoints are under `/api/v1/`. Authentication is HTTP Basic Auth (email:password).

## Authentication

```
Authorization: Basic base64(email:password)
```

All endpoints return 401 if credentials are invalid/missing, 403 if insufficient permissions.

---

## Time Off Requests

### GET /api/v1/time_off_requests

Returns paginated list of time off requests (scoped by role).

**Response 200:**
```json
{
  "data": [
    {
      "id": "1",
      "type": "time_off_request",
      "attributes": {
        "start_date": "2026-05-01",
        "end_date": "2026-05-03",
        "status": "pending",
        "business_days": 3,
        "notes": null,
        "user_id": 5,
        "time_off_type_id": 1,
        "created_at": "2026-04-19T18:00:00Z",
        "updated_at": "2026-04-19T18:00:00Z"
      }
    }
  ],
  "meta": { "total": 42, "page": 1, "pages": 3 }
}
```

### GET /api/v1/time_off_requests/:id

Returns a single time off request.

**Response 200:**
```json
{
  "data": {
    "id": "1",
    "type": "time_off_request",
    "attributes": { ... }
  }
}
```

**Response 404:**
```json
{ "errors": ["Not found"] }
```

### POST /api/v1/time_off_requests

Creates a new time off request for the authenticated user.

**Request:**
```json
{
  "time_off_request": {
    "time_off_type_id": 1,
    "start_date": "2026-05-01",
    "end_date": "2026-05-03",
    "notes": "Family vacation"
  }
}
```

**Response 201:** Returns the created request (same structure as GET).

**Response 422:**
```json
{ "errors": ["Start date cannot be in the past", "exceeds annual vacation cap"] }
```

### PATCH /api/v1/time_off_requests/:id

Updates a pending time off request.

**Request:** Same fields as POST (all optional).

**Response 200:** Returns the updated request.

---

## Approvals

### POST /api/v1/approvals

Approves a time off request. Requires manager or admin role.

**Request:**
```json
{
  "time_off_request_id": 1,
  "notes": "Approved"
}
```

**Response 201:**
```json
{
  "data": {
    "id": "1",
    "type": "approval",
    "attributes": {
      "step": "manager",
      "notes": "Approved",
      "approver_id": 2,
      "time_off_request_id": 1,
      "created_at": "2026-04-19T18:00:00Z"
    }
  }
}
```

**Response 403:** Returned when trying to approve own request, or when not authorized.

**Response 422:**
```json
{ "errors": ["You cannot approve your own request"] }
```

---

## Users

### GET /api/v1/users

Returns paginated list of users. **Admin only.**

**Response 200:**
```json
{
  "data": [
    {
      "id": "1",
      "type": "user",
      "attributes": {
        "email": "john@example.com",
        "first_name": "John",
        "last_name": "Doe",
        "full_name": "John Doe",
        "role": "employee",
        "vacation_days_per_year": 20,
        "department_id": 1,
        "manager_id": 2
      }
    }
  ],
  "meta": { "total": 12, "page": 1, "pages": 1 }
}
```

### GET /api/v1/users/:id

Returns a single user. Admin can view any user; others can only view themselves.

**Response 200:** Single user (same structure as array item above).

---

## Error Responses

| Status | Meaning |
|--------|---------|
| 401 | Unauthorized — missing or invalid credentials |
| 403 | Forbidden — insufficient role permissions |
| 404 | Not found |
| 422 | Unprocessable entity — validation errors |
