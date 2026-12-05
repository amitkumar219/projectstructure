# SEHD Application Modernization Implementation Prompt

> Use this prompt in a new Copilot session to implement a modern equivalent of the existing SEHD application. The supplied source calls this application SEHD/OATH SEHD CMS. The name “App Directory” does not occur as an application name in this repository, so use SEHD as the application identity unless the owner supplies a rename.

## Role and objective

Act as a Principal .NET architect, React architect, SQL Server architect, security engineer and enterprise UI engineer. Rebuild the existing application without omitting discovered functionality. Reuse the SQL Server schema where practical, but improve API design, UI, authorization, transaction boundaries and testability. Do not invent business rules; preserve every verified behavior below and mark unverified behavior explicitly.

## Existing application baseline

- ASP.NET Core 6 MVC/Razor monolith.
- 114 source `.cshtml` views, 38 JavaScript files, 18 controller source files, 13 service implementations, 80 EF entities, 64 EF configurations and 14 SQL scripts.
- Custom LDAP-backed login and session/menu authorization.
- SQL Server via EF Core and direct `DbCommand`/stored procedures.
- Shared UNC case-file storage.
- SMTP, LDAP, Microsoft Graph/Outlook, PDF/Word/Excel, legacy HTTP API and calendar integrations.
- SQL Server live catalog verification was not available to this assessment. Preserve database objects until live metadata is confirmed.

## Target solution

Create a modular monolith initially:

- React + TypeScript + Vite.
- React Router.
- Material UI or a justified enterprise design system.
- TanStack Query.
- React Hook Form.
- Zod.
- ASP.NET Core Web API, C#, Clean Architecture and Dependency Injection.
- EF Core for application CRUD; Dapper only for justified reporting/procedure-heavy reads.
- Swagger/OpenAPI.
- Serilog plus centralized exception/problem-details handling.
- SQL Server migrations and versioned seed scripts.
- xUnit, React Testing Library, Vitest and Playwright.

Recommended solution projects:

- `SEHD.AppHost` or API composition root.
- `SEHD.Domain`.
- `SEHD.Application`.
- `SEHD.Infrastructure`.
- `SEHD.Contracts`.
- `SEHD.Web` React application.
- `SEHD.UnitTests`, `SEHD.IntegrationTests`, `SEHD.E2ETests`.

Use modular bounded contexts: Identity/Authorization, Case, Conference, Notice/Document, Import/Withdrawal, Report, User/Role Administration, Master Data and File Storage.

## Mandatory modules

### 1. Authentication and navigation

Implement:

- LDAP-backed login unless the owner replaces identity integration.
- Secure cookie/JWT/claims strategy; selected strategy must preserve the existing session timeout and role behavior.
- Role/menu API that returns authorized navigation.
- Restricted-route enforcement with HTTP 403 for unauthorized resources.
- Logout, not-found and not-authorized pages.
- Eight-hour inactivity behavior or owner-approved equivalent.
- All API mutations require authenticated principal and policy/resource authorization.

### 2. Dashboard and case enquiry

Create:

- Role-sensitive dashboard shell.
- Upcoming hearings.
- Upcoming pre-hearing conferences.
- Compliance overdue.
- Upcoming resolution/no PHC.
- Decision due.
- Task queue.
- IHO/Settlement Officer dashboard variants.
- Live case enquiry/search by case number and student names/DOB where supported.
- Conference calendar.
- Settlement calendar.
- Working-draft/work-product list and case-file actions.
- Server-side sorting, filtering and pagination.

Preserve the dashboard SQL procedures and first implement adapters behind their existing result shapes. Optimize later only after live SQL execution-plan review.

### 3. Case registration and details

Create search/create/edit case workflows with case tabs equivalent to:

- Case Details.
- Calendar/Schedules.
- Amendments and Extensions.
- Case Notes.
- The Record/attachments.
- Drafts/Work Product.
- Case History.
- Conference History.
- Notice.
- Permissions.
- Conditional SET/SETSS areas.

Preserve/modernize fields discovered in the existing Razor screens and `SehdCase` entity. Required case operations:

- Case number validation and uniqueness behavior.
- New/edit/close/reopen/delete operations.
- Schedules and adjournment.
- Extensions/amendments and compliance recalculation.
- Case access grants/revokes.
- Counsel firm/counselor and DOE attorney maintenance.
- School district, IHO, NYSED case number and coded lookup fields.
- Case notes and attachments.
- Case event history.

For case updates:

- Detect original-versus-current values.
- Ignore cosmetic whitespace-only changes.
- Detect lookup-ID changes using underlying values but display resolved names.
- Create old/new field-change text.
- Create separate manual and import event categories.
- Preserve an existing no-op/save-skipped audit rule.

### 4. Case Import

Build a React Excel upload/preview/validate/apply workflow.

Supported fields:

- Case Number.
- Student Last Name.
- Student First Name.
- Request Date.
- Compliance Date.
- Hearing Date.
- Omnibus.
- Appt Type/Case Type/Filer Code/IHO-related fields, mapped as the existing page validates them.
- Law Firm/Group.
- Appointed IHO.
- IHO email.

Server rules:

- Parse Excel only in browser for preview.
- Revalidate every row and every lookup server-side.
- Never trust client `Found`, `ClassificationId`, IHO IDs or status values.
- Existing CaseNumber updates the existing case.
- Missing valid CaseNumber inserts the case.
- Invalid rows become Skipped and remain in batch log.
- Save failures become Failed with a row-level message.
- Batch summary is three categories: Case Inserted, Case Updated and Error.
- UI must show only consolidated category summaries in the existing Import Log popup/view.
- Detail data may be available to APIs/database but must not change the consolidated UI.

Per-case import detail:

- Store one `SEHD_CASE_IMPORT_LOG_DETAIL` row per case/Excel row.
- Keep existing `Message` as a short consolidated text such as `Updated columns: Student Last Name, Hearing Date`.
- Store full field-level old/new text in `DetailedChanges` using the same format as Case History.
- Set `CreatedCaseId` to the actual case ID when possible.
- Use `RefRow`, `CaseNumber`, `StudentLastName`, `Status` and batch `LogId`.
- A one-import-batch, one-case update with multiple fields must produce one Case History event and contain all changed fields in one semicolon-separated `EVT_DESC`.
- Do not create duplicate history events due to multiple HTTP submissions.
- Add an idempotency key or server-side request guard for apply operations.
- Disable/hide the import action during the in-flight request and block re-entrant calls.
- The existing import update event is coded event type 15 `CASEIMPUPD / Case Updated By Case Import`.
- Run only for genuine field changes.

Field display format:

- Normal: `The {Field} has been changed from {Old} to {New}`.
- Blank → value: `The {Field} has been set to {New}`.
- Value → blank: `The {Field} has been cleared (previously {Old})`.
- Lookup values must display resolved names, not IDs.

Case Import and Case History join on `CreatedCaseId = EVT_CASE_ID` or preferably also use a dedicated import-history-event link only if approved. `EVT_EVENT_TYPE_ID = 15` identifies Case Import updates.

For this repair, do not delete or merge existing duplicate history rows unless explicitly approved. The UI fix must prevent future duplicates.

### 5. Case Withdrawal

Implement manual and bulk withdrawal workflows:

- Manual reason/date/case numbers.
- XLS/XLSX upload, validation and apply.
- Download Excel template.
- Row status, message and history.
- Apply re-submission protection.
- Preserve existing withdrawal reason and IHO/system-IHO validation behavior.

### 6. Conferences

Implement:

- Conference add/edit/delete/list/calendar views.
- Participants and outcomes.
- Weekend/holiday/office-closure/past-date and IHO-unavailability validation.
- Calendar block resolution and settlement scheduling.
- Conflict detection.
- Attachments and email drafts.
- Email/ICS invitations when enabled.
- Conference history on case details.

### 7. Notices, templates and mail merge

Implement:

- Notice template CRUD.
- Header/field mapping and placeholder resources.
- Notice preview and redacted PDF preview.
- Send notice and email history.
- PDF/Word/Excel mail merge.
- Case/notice attachments.
- Template versioning and safe HTML/PDF rendering.

### 8. Reports

Implement responsive reports for:

- Compliance overdue 14 days.
- Upcoming hearing.
- Upcoming pre-hearing conference.
- Upcoming resolution/no PHC.
- Decision due.
- Settlement events/details.
- IHO case load.
- Task list and transaction report.
- Report date/filter controls and export behavior.

Reuse existing SQL procedures until live behavior is catalog-verified, then encapsulate them as read repositories.

### 9. Administration and management

Implement:

- Users/add/edit/modify/role assignment.
- Role resources/menu security.
- Email templates/notifications.
- Counsel firms/counselors.
- IHO approval, assignment and reassignment.
- District management and case assignments.
- Settlement slots/calendar/case assignment.
- School years, holidays and calendar blocks.
- Security/resource maintenance.

## UI requirements

Create a modern enterprise responsive layout:

- Persistent sidebar and header.
- Breadcrumbs.
- Role menu.
- Loading/empty/error states.
- Reusable enterprise form components.
- Server-side Material/grid data tables.
- Sorting, filtering and pagination.
- Date/time controls with timezone rules.
- Modals for history, attachments, conferences and assignment.
- Toast and validation summaries.
- Accessible labels, keyboard navigation, focus and WCAG-compatible contrast.
- Preserve existing values/labels and conditional fields rather than redesigning business semantics.

## API design

Use RESTful OpenAPI endpoints, for example:

- `/api/cases`, `/api/cases/{caseId}`.
- `/api/cases/{caseId}/events`.
- `/api/cases/{caseId}/schedules`.
- `/api/cases/{caseId}/extensions`.
- `/api/cases/import/validate`, `/api/cases/import/apply`, `/api/case-import-logs`.
- `/api/cases/withdrawals/validate`, `/api/cases/withdrawals/apply`.
- `/api/conferences`.
- `/api/notices`, `/api/notice-templates`.
- `/api/reports/{reportName}`.
- `/api/admin/users`, `/api/admin/roles`, `/api/admin/resources`.

Every endpoint must have:

- Authentication/authorization policy.
- Request/response contracts.
- Fluent/Zod/RHF validation on frontend and server validation on backend.
- Cancellation tokens.
- ProblemDetails for errors.
- Correlation ID.
- Audit metadata.

Keep temporary compatibility routes only if the existing MVC app must run in parallel.

## Database requirements

Reuse existing SQL Server tables initially:

- `SEHD_CASE`, `SEHD_CASE_SCHEDULE`, `SEHD_CASE_EXTENSION`, `SEHD_CASE_NOTE`, `SEHD_CASE_EVENT`, `SEHD_CASE_ACCESS_PERMISSION`, `SEHD_ADDRESS`, `SEHD_CASE_SCHOOL_YEAR`, `SEHD_CASE_SETTLEMENT_SCHEDULE`.
- `SEHD_CONFERENCE_SCHEDULE`, `SEHD_IHO_UNAVAILABILITY`, `SEHD_SETTLEMENT_SCHEDULE`, `SEHD_CALENDAR_BLOCKS` if deployed.
- `SEHD_CASE_IMPORT_LOG`, `SEHD_CASE_IMPORT_LOG_DETAIL` and coded event type 15.
- `SEHD_NOTICE_TEMPLATE`, notice field/mapping/resource tables and letter tables.
- `SEHD_USERS`, `SEHD_USER_ROLE`, `SEHD_ROLE`, `SEHD_ROLE_RESOURCES`, `SEHD_MENU_FUNCTION`.
- Counsel, district, school-year, IHO and coded lookup tables.
- Activity/error/audit and reassignment notification tables.

Version all migrations and seed data. Preserve `EVT_ID`, `EVT_CASE_ID`, `EVT_DESC`, `EVT_DETAILS`, `EVT_EVENT_TYPE_ID`, event type coded values and existing identifiers. Verify live procedure/index/object definitions before redesign.

## Field mappings

Implement mapping documentation for all UI fields. At minimum map:

- UI case fields to `SEHD_CASE` columns.
- UI schedule fields to `SEHD_CASE_SCHEDULE`.
- Import fields to `CaseImportHelperModel` and `SEHD_CASE`.
- Import batch/detail fields to `SEHD_CASE_IMPORT_LOG`/`SEHD_CASE_IMPORT_LOG_DETAIL`.
- Event fields to `SEHD_CASE_EVENT`.
- Conference fields to `SEHD_CONFERENCE_SCHEDULE` and draft/attachment tables.
- Notice fields to template/field-mapping/letter tables.
- User/role/menu fields to user/role/resource tables.

Do not expose raw SQL IDs unless the UI deliberately needs them.

## Security requirements

- Secure SQL parameterization and EF LINQ.
- Resource/action policy authorization.
- Anti-forgery/CSRF protection or secure API cookie design.
- Strict file upload size/type/name/path controls.
- LDAP LDAPS certificate validation.
- TLS SMTP/Graph/legacy API settings.
- Secret store and environment configuration.
- Security headers and CSP/CORS allow-list.
- Audit actor/action/resource/before-after values.
- Central logging without passwords/tokens/secrets.
- XSS-safe rendering and HTML sanitization.

## Performance and cloud readiness

- Use async I/O and cancellation.
- Paginate/granularize API responses.
- Use projections and `AsNoTracking` for reads.
- Add SQL indexes based on live query plans.
- Add bounded import/withdrawal batch processing.
- Add idempotency for apply operations.
- Externalize SMTP, LDAP and storage behind interfaces.
- Use queued jobs for slow email/document processing.
- Add health checks and correlation tracing.
- Make services stateless.
- Use blob/object storage abstraction for future migration.
- Containerize API and UI without Azure-only dependencies.

## Testing and acceptance

### Unit/integration

- Domain and case field-change comparison tests.
- Import validation/update/insert/failure tests.
- Import double-submit/idempotency tests.
- Withdrawal validation tests.
- Conference holiday/weekend/closure/IHO availability tests.
- IHO reassignment duplicate-prevention tests.
- SQL Server integration tests.
- API contract/authorization tests.

### E2E

- Login/logout and role denial.
- Dashboard navigation.
- Case search, create and edit.
- Case schedules/extensions/notes/permissions.
- Case history old/new field display.
- Import one case/one field.
- Import one case/multiple fields; verify one consolidated history event.
- Import UI repeated-click protection.
- Import no-change case behavior.
- Withdrawal manual/bulk.
- Conference add/conflict/outcome/attachment.
- Notice send/preview/template.
- Report filters/exports.
- Admin/manage CRUD.

An implementation is complete only when fields, workflows, APIs, SQL writes, role restrictions, messages and regression tests are verified.

## Implementation roadmap

1. Create solution foundation and development environment.
2. Establish design system and responsive shell.
3. Add shared React form/grid/modal/date/filter components.
4. Implement ASP.NET Core clean architecture/API foundation.
5. Integrate SQL Server mappings and live schema verification.
6. Implement authentication and policy authorization.
7. Implement master data and dashboard.
8. Implement case lifecycle/history.
9. Implement import/withdrawal and idempotency.
10. Implement conference/notices/documents/reports/admin.
11. Add integration tests and Playwright journeys.
12. Run security, performance and SQL-plan reviews.
13. Prepare deployment, migration and rollback procedures.

## Verified live QA schema facts

The QA database `oat_sehd01_qa` on `msdwvd-oatata01\DEVE16I1` has been catalog-verified read-only:

- 66 user tables and 689 user-table columns.
- 25 foreign keys and 76 named indexes.
- 8 stored procedures; no views, functions or triggers found in the accessible catalog.
- `SEHD_CASE_IMPORT_LOG_DETAIL.DetailedChanges` is deployed and nullable.
- Coded event type 15 is deployed as `CASEIMPUPD` / `Case Updated By Case Import`.

Live row counts and execution plans remain to be collected before performance redesign or cleanup approval.

## Unverified requirements and open questions

- Live SQL Server object catalog was not available; deployed schemas/procedures/indexes may differ.
- Complete live menu/resource/role matrix was not available.
- Active Graph/Outlook credentials and flags require runtime verification.
- Legacy HTTP API authentication/contract was not fully verified.
- UNC paths and access policies require environment verification.
- Exact runtime status for legacy alternate dashboard views must be confirmed.
- Existing duplicate import history events in the database must be preserved until data-cleanup approval.
