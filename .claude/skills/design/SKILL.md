---
name: design
description: Apply modern UI/UX to all views using Bootstrap 5. Use Chrome MCP to screenshot every view after changes and iterate until everything looks clean and well aligned.
allowed-tools: Bash(bin/dev) Read Write
---
 
Apply modern UI/UX design to all views in the application.
 
Read all files in `app/views/` before starting.
Read `app/views/layouts/application.html.erb` first.
 
## Design Rules — follow these across every view
 
- **Bootstrap 5 only** as the base framework — no additional CSS frameworks
- **One custom CSS file** at `app/assets/stylesheets/application.css` for small overrides only — sidebar width, custom colors, minor tweaks that Bootstrap utilities can't handle cleanly
- **Sidebar layout** — use a left sidebar for navigation, not a top navbar
- **Flat and simple** — no nested cards, no border-radius divs inside other border-radius divs
- **Clean spacing** — use Bootstrap spacing utilities (`mb-3`, `px-4`, etc.), never cramped
- **Typography** — use Bootstrap typography classes, clear hierarchy between headings and body
- **Tables** — use `table table-hover table-borderless` for list views, clean and minimal
- **Forms** — use `form-control`, `form-label`, proper spacing between fields
- **Buttons** — consistent styles per action: `btn-primary` for submit, `btn-outline-secondary` for cancel, `btn-danger` for destructive actions
- **Status badges** — Bootstrap badge classes with semantic colors: pending = `bg-warning`, approved = `bg-success`, denied = `bg-danger`
- **Flash messages** — dismissible Bootstrap alerts at the top of the main content area
## Layout Structure
 
Use this structure for all authenticated views:
 
```
<body>
  <div class="d-flex">
    <!-- Sidebar -->
    <nav class="sidebar"> ... </nav>
 
    <!-- Main content -->
    <main class="flex-grow-1 p-4"> ... </main>
  </div>
</body>
```
 
Sidebar should include:
- App name at the top
- Navigation links: Dashboard, My Requests, Approvals (if manager/admin), Users (if admin)
- Current user name + role badge at the bottom
- Clean and minimal — no nested cards inside the sidebar
## Login Page
 
Modernize the login page:
- Centered card on a clean background — single card, not nested
- App name at the top
- Clean form with proper spacing
- Single `btn-primary` submit button full width
- No unnecessary elements
## Steps
 
### 1. Update the layout
Modify `app/views/layouts/application.html.erb` with the sidebar structure.
Add any sidebar-specific styles to `app/assets/stylesheets/application.css`.
Use Chrome MCP to screenshot `localhost:3000` after saving.
If misaligned or broken — fix and screenshot again. Repeat until clean.
 
### 2. Update each view
Work through views in this order:
1. Login / Devise sessions
2. Time off requests index
3. Time off request show
4. New / edit time off request form
5. Approvals
6. Users index (admin)
After modifying each view file:
- Use Chrome MCP to take a screenshot
- Review for alignment issues, nested cards, cramped spacing
- Fix any issues
- Take another screenshot
- Repeat until the view looks clean and well aligned
### 3. Final pass
After all views are updated:
- Use Chrome MCP to navigate through the full app as a logged-in user
- Take a screenshot of every page
- Save all screenshots to `docs/screenshots/`
- Report any remaining issues
## Rules
- Never nest a `card` inside another `card`
- Every view must look clean at 1280px wide
- Custom CSS is allowed but keep it minimal — prefer Bootstrap utilities first
- Do not move on to the next view until the current one looks good in the screenshot