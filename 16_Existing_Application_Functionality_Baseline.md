# 16 — Existing Application Functionality Baseline

This baseline is mandatory for modern-equivalent acceptance. The replacement must not mark a module complete until behavior, authorization, field mappings and database effects are verified.

## Authentication/navigation

- LDAP login and logout.
- User/session/menu restoration.
- Role-sensitive landing/dashboards.
- Restricted-action denial.
- Landing/not-authorized/not-found behavior.

## Dashboard/enquiry

- Role-specific dashboards.
- Upcoming hearing/conference/compliance/resolution/decision/task views.
- Live case search and case navigation.
- Work-product/draft grids and case-file operations.
- Settlement Officer dashboard/settlement views.

## Cases

- Search/create/edit/close/reopen/delete cases.
- Case number validation and NYSED case number support.
- Case details, schedules, amendments, extensions, notes and compliance.
- Attachments, folders and work products.
- Case access permissions.
- Counsel firm/counselor/DOE attorney data.
- Case history and conference history.
- Field-level old/new “View Changes” behavior.

## Bulk operations

- Case Import Excel parse/validate/apply/import-history consolidated UI.
- Per-row import audit; batch summary; field-level detailed audit; distinct case import update event.
- Withdrawal Excel/manual validate/apply/history/template flows.
- Double-submit protection/idempotency for apply operations.

## Conferences

- Conference calendar/add/edit/cancel/outcome workflows.
- Holiday, weekend and IHO availability/business-date validation.
- Participants and conflicts.
- Conference attachments and email drafts.
- Conference history.

## Notices/templates/mail merge

- Notice template CRUD and preview/redaction.
- Field mapping/placeholders and resources.
- Notice send/preview/email history.
- PDF/Word/Excel mail merge and case export.

## Reports

- Compliance overdue, upcoming hearings/PHC/hearing/resolution/decision/task/IHO-load/report views.
- Server-side filters and exports.

## Management/administration

- User and role/resource administration.
- Email templates/notifications.
- Counsel firm/counselor/district/holiday/school-year/IHO approval and calendar block management.
- Settlement calendar/slot/case assignment.
- Menu and resource security maintenance.

## File/document operations

- Upload/download/rename/delete case files.
- Protected shared UNC folder behavior.
- Create Word/Excel/PDF or work-product documents.
- Folder navigation and case-folder creation.

## Integrations

- LDAP login.
- SMTP emails.
- Outlook/Graph where enabled.
- UNC file storage.
- Legacy HTTP API where used.

## Audit

- Case event history.
- Import/withdrawal details and batch summaries.
- Activity/error logging.
- IHO reassignment transition audit/deduplication.
- Notice/email/conference history where existing.

## Unverified from source-only analysis

- Complete live menu/role matrix.
- Complete live SQL object catalog and live procedure signatures.
- Exact runtime deactivated/feature-flagged modules.
- Live database row constraints and execution plans.
- Active external integration credentials/tenants and Graph permissions.

## QA live catalog status

- Live QA catalog verification is complete for object names, 66 user tables, 689 user-table columns, 25 foreign keys, 76 named indexes and 8 stored procedures.
- No live views, functions or triggers were found in the accessible QA catalog.
- Live row counts and execution plans were not collected.
- `DetailedChanges` and coded event type 15 are confirmed deployed in QA.
