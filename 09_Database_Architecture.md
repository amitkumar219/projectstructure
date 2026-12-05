# 09 — Database Architecture

## Verification scope

The live QA database was verified through SQL Server connectivity:

- Server: `msdwvd-oatata01\DEVE16I1`
- Database: `oat_sehd01_qa`
- SQL Server product version: `17.0.5015.4`
- 66 user tables, 689 columns in user tables, 25 foreign keys, 76 named indexes in the detailed extract
- 8 stored procedures, 0 views, 0 functions and 0 triggers found in the accessible QA catalog

The detailed read-only extracts are stored in `QA_Live_Catalog_Details.json`, `QA_Live_Columns.csv`, `QA_Live_ForeignKeys.csv`, `QA_Live_Indexes.csv`, and `QA_Live_Procedures.csv`. Live row counts and execution plans were not collected in this pass.

> QA live verification correction: the database has 66 user tables, 689 columns in user tables, 25 foreign keys, and 76 named indexes. `SEHD_CASE_IMPORT_LOG_DETAIL.DetailedChanges` is present as nullable `nvarchar`/`nvarchar(max)`, and coded event type 15 is present as `CASEIMPUPD` / `Case Updated By Case Import`.
>
> Catalog count note: the earlier raw `sys.columns` count of 1938 included system metadata columns. The verified application/user-table count is 689 columns across 66 tables.

## Database access

- SQL Server via `OATHSEHDConnectionDB` in `appsettings`/DbContext configuration.
- EF Core 6 is the primary ORM.
- Raw `DbCommand`/stored procedures are used for dashboard/report operations.
- Legacy and modern EF contexts both target the same database family.

## Core domains

### Case management

- `SEHD_CASE` — primary case record.
- `SEHD_CASE_SCHEDULE` — hearings/calendars/schedules.
- `SEHD_CASE_EXTENSION` — amendments/extensions.
- `SEHD_CASE_NOTE` — case notes.
- `SEHD_CASE_EVENT` — audit/history events.
- `SEHD_CASE_ACCESS_PERMISSION` — case-level permission grants.
- `SEHD_CASE_SCHOOL_YEAR` — school-year links.
- `SEHD_CASE_SETTLEMENT_SCHEDULE` — settlement scheduling.
- `SEHD_ADDRESS` — address data.
- `SEHD_CASE_IMPORT_LOG` / `SEHD_CASE_IMPORT_LOG_DETAIL` — bulk import batch and row details.
- `SEHD_CASE_WITHDRAWAL_LOG` / detail objects or scripts — bulk/manual withdrawal audit, if present/deployed.
- `SEHD_CASE_IHO_REASSIGN_NOTIFICATION` — reassignment notification transition deduplication.

### Conferences

- `SEHD_CONFERENCE_SCHEDULE`
- `SEHD_IHO_UNAVAILABILITY`
- `SEHD_SETTLEMENT_SCHEDULE`
- `SEHD_CALENDAR_BLOCKS` / calendar block entities/configuration
- `SEHD_CASE_EMAIL_DRAFT`

### Notices/documents

- `SEHD_NOTICE_TEMPLATE`
- `SEHD_NOTICE_FIELD_MAPPING`
- `SEHD_NOTICE_FIELD_DATA`
- `SEHD_NOTICE_RESOURCES`
- `SEHD_CODED_NOTICE_PLACEHOLDER`
- `SEHD_LETTER`
- `SEHD_LETTER_PRINTING`
- `SEHD_LETTER_PRINTING_BLOB`
- `SEHD_EMAIL_NOTIFICATIONS_AUDIT`
- `SEHD_USERS_NOTICES`
- `SEHD_USERS_RESOURCES`

### Users/security

- `SEHD_USERS`
- `SEHD_USER_ROLE`
- `SEHD_ROLE`
- `SEHD_ROLE_RESOURCES`
- `SEHD_ROLE_TYPE`
- `SEHD_MENU_FUNCTION`
- `SEHD_ACTIVITY_LOG`
- `SEHD_ERROR_LOG`

### Counsel/district/resources

- `SEHD_COUNSEL_FIRMS`
- `SEHD_COUNSELORS`
- `SEHD_DOE_ATTORNEY`
- `SEHD_CODED_COUNSEL`, `COUNSEL_TYPE`
- `SEHD_CODED_DISTRICT`
- `SEHD_CODED_SCHOOL_YEAR`
- `SEHD_CODED_IHO`
- `SEHD_CODED_HOLIDAYS`
- `SEHD_CODED_ADDRESS_TYPE`, state/country and representative lookups

## Key relationships

- Case event → case.
- Import log detail → import log and optional case.
- Conference schedule → case/IHO/user metadata.
- IHO unavailability → IHO/user.
- Email draft → case/user.
- Reassignment notification → case and previous/new IHO transition.
- User role → user and role.
- Counsel/firm relationships through coded/counsel entities.
- Letter/printing entities relate notices and case events where modeled.

## Important constraints and indexes

- Primary keys are configured for the 64 EF-mapped tables.
- Foreign keys exist for core case/import/conference/user relationships.
- Unique user constraint is present in EF metadata.
- Unique transition index: `UQ_CaseIhoReassignNotification_Transition` over case/previous/new IHO.
- Dashboard indexes are added for case and case-schedule dashboard filtering.
- Import log detail has a `LogId` index and cascade delete from batch log.
- Import history detail has optional `DetailedChanges` `NVARCHAR(MAX)` in the current feature script and EF mapping.

## Database change strategy

- Reuse the live schema until a separate modernization data model is approved.
- EF migrations and idempotent SQL scripts must be consolidated into migration-controlled versioning.
- Add migration guards for existing deployed objects.
- Preserve backward-compatible columns and APIs during the migration period.
- Do not rename historical/coded values (event type 15 etc.) without a compatibility plan.
