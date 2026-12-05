# 01 — Application Overview

## Application identity

- **Name in repository:** SEHD / OATH SEHD CMS.
- **Requested modernization name:** “App Directory” was used in the supplied master prompt, but no source or project identifies a separate application named App Directory. The subject application is the SEHD application; the requested deliverable filename is retained.
- **Purpose:** manage special education hearings and related OATH case operations: case registration/search/details, hearing officers (IHO), conferences, notices, settlements, extensions, withdrawals, imports, reporting, counsel/district resources, case access, documents, and case history.
- **Technology:** ASP.NET Core 6 MVC/Razor, jQuery/JavaScript, EF Core 6, SQL Server, Serilog, LDAP, SMTP, UNC/shared-drive storage, legacy HTTP integration, PDF/Word/Excel libraries.

## Repository scope

- Solution: `SEHD.sln`
- Three solution projects:
  - `SEHD` — web MVC application.
  - `SEHD.Services` — service/business logic and EF access.
  - `SEHD.Entities` — DbContext, models, mappings, migrations, utilities.
- Additional test project: `SEHD.Services.Tests` exists but is not in `SEHD.sln`.
- 114 source .cshtml views (excluding build output).
- 38 JavaScript source files.
- 18 top-level controller source files, including 17 endpoint/infrastructure controllers plus `BaseController`.
- 13 service implementation files and 13/related interface files.
- 80 entity model files and 64 EF entity configurations.
- 14 SQL deployment/feature scripts in `SEHD/Sql`.

## Major user roles and operating areas

- System and administrative users.
- Hearing Officers and managers.
- Settlement Officers.
- Operations staff handling notices and queues.
- Counsel and school/district-related users represented by resource and coded tables.
- Role menus and permissions are loaded through session-backed `UserDTO`/menu structures and server-side restricted-action checks.

## Modules

1. Authentication and session establishment.
2. User dashboards and case enquiry.
3. Case registration and editing.
4. Case details, history, schedules, extensions, notes, attachments, permissions and compliance.
5. Conferences and conference history.
6. Bulk case import and import history.
7. Case withdrawals and withdrawal history.
8. Notices, notice templates, mail merge and email drafts.
9. Reports and dashboards.
10. Hearing Officer assignment/reassignment and IHO resources.
11. Settlement calendar and settlement scheduling.
12. Counsel firm/counselor/district/school-year/holiday management.
13. Administration of users, roles, resources and email templates.
14. Shared-drive document and work-product management.

## Top-level business objective

Preserve all case-processing operations, role restrictions, auditability, field-level history, documents, reporting, notifications and bulk-import behavior while modernizing the UI, API contracts and service architecture.

## Verification limitations

- A live SQL Server database was not available to this analysis session. Database facts are from EF mappings, migrations, SQL scripts, and application code.
- The repository does not expose a database project or complete live schema dump.
- The complete runtime menu/user-role matrix is database-driven and could not be fully verified.
- Several legacy alternate or deactivated integrations remain in source and require runtime/environment validation.

## Live QA database verification

- Successfully connected read-only to `msdwvd-oatata01\DEVE16I1/oat_sehd01_qa`.
- Verified 66 user tables, 689 user-table columns, 25 foreign keys and 76 named indexes.
- Verified 8 stored procedures and no live views/functions/triggers in the accessible catalog.
- Verified `SEHD_CASE_IMPORT_LOG_DETAIL.DetailedChanges` and coded event type 15.
- Live row counts and execution plans are still pending; runtime menu/user-role and external integration configuration require separate verification.
