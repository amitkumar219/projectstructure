# 02 — Current Architecture

## Solution structure

| Project | Target | Responsibility |
|---|---|---|
| `SEHD` | net6.0 | ASP.NET Core MVC web app, Razor views, controllers, filters, legacy BLL/DAL, utilities and static assets |
| `SEHD.Services` | net6.0 | Domain/application services, EF Core operations, report/import/withdrawal logic and integration orchestration |
| `SEHD.Entities` | net6.0 | EF DbContext, entity models, configurations, DTO/helper models, migrations and email/LDAP utilities |
| `SEHD.Services.Tests` | net6.0 | xUnit tests; not included in `SEHD.sln` |

Dependency direction: `SEHD` → `SEHD.Services` → `SEHD.Entities`; `SEHD` also references `SEHD.Entities` directly.

## Web architecture

- ASP.NET Core MVC with Razor server-rendered views.
- Controllers are both MVC and AJAX/JSON endpoints.
- Custom session-based authentication; no ASP.NET Identity claims principal flow.
- jQuery, Bootstrap-style CSS, DataTables-like grids, Select2, FullCalendar and other page-local JavaScript.
- SheetJS is used for Excel import/export parsing.
- `Serilog` writes console/rolling-file logs.
- `MemoryDistributed`/in-memory session support configured with an eight-hour idle timeout.

## Backend service boundaries

- `CaseService`: case lifecycle, schedules, compliance, extensions, access, IHO assignment, imports, withdrawals, notes and history.
- `ConferenceService`: conferences, conflict/business-date rules, IHO availability, blocks and invitations.
- `ManageService`: counselor/counsel firm/settlement/IHO/district and integration operations.
- `NoticeService`: notice templates and send/history workflows.
- `ReportService`: report data operations.
- `MailMergeService`: document merge operations.
- `UserService`, `RoleService`, `LoginService`: users, role resources and login.
- `LogService`: database activity/error logs.
- `CodedService`: lookup/coded data.
- `Generic<T>`: low-level basic EF CRUD.

Legacy web BLL/DAL classes remain for older code paths (`OathBLL`, `ManageUsersBLL`, `NoticeBLL`, `OathDAL`, `ManageUsersDAL`).

## Data access

- Primary EF context: `OathSehdDBContext`.
- Legacy EF context: `OATH_SEHD_CMSINT_DB_Context`.
- Both contexts are registered against the SQL Server connection named `OATHSEHDConnectionDB`.
- EF Core/ChangeTracker performs ordinary CRUD and field-level auditing.
- Direct SQL/`DbCommand` and stored-procedure calls are used for dashboard/report paths.
- Dapper is referenced, but source evidence shows direct EF and `DbCommand` dominate current data access; every Dapper use should be assessed before migration.
- EF migrations exist under `SEHD.Entities/Migrations`, but multiple deployment scripts are also used for feature-specific schema changes.

## Authentication and authorization

- `LDAPAuthentication` validates NYC domain credentials over LDAPS and loads the profile.
- Login stores serialized `UserDTO` and role/menu keys in session.
- `BaseController.OnActionExecuting` enforces login and restricted menu/action checks.
- Restricted menu actions can return redirects or HTTP 403 to AJAX callers.
- Global audit filter is registered, but audit repository insertion is commented out.
- `ExceptionFilter` and `LogFilterAttribute` are present but not complete for centralized handling.

## External integrations

- LDAP/NYC identity directory.
- SMTP relay `doittsmtp.nycnet` port 25.
- Microsoft Graph/Azure Identity packages and Outlook/calendar code.
- UNC shared-drive case-file storage.
- Legacy HTTP API at `WebAPI_URL` for some case operations.
- PDF/Word/Excel and image/document libraries.

## Configuration and deployment

- SQL and integration settings are externalized in `appsettings*.json` and `AppSettings`.
- IIS in-process hosting is configured by `web.config`.
- Kestrel/IIS upload limits are raised for large documents.
- Session cookie is secure/HTTP-only with an eight-hour timeout.
- Serilog rolling-file and database logging coexist.

## Architectural debt

- Mixed MVC, AJAX, EF, raw SQL, legacy BLL/DAL and direct external integrations.
- Two EF contexts and two login/user data models.
- Session/role logic is not a claims-based authorization system.
- Audit insert is disabled.
- Database feature changes are split between EF migrations and idempotent SQL scripts.
- Several placeholder or disabled integrations remain source-visible.
- Some controller/service methods are large and combine validation, persistence, logging and notifications.
