# 10 — SQL Object Assessment

## SQL scripts inventoried

14 SQL source scripts:

- `usp_sehd_fld_data.sql`
- `NysedCaseNo_Script.sql`
- `NycOfficeClosureDateManagementMenu_Script.sql`
- `MasterUAT_Script.sql`
- `GetFilerCodeAndCaseType_Query.sql`
- `FixManageMenuParent_Script.sql`
- `FixBlockGroupIdColumn.sql`
- `Dashboard_StoredProcedures.sql`
- `CaseWithdrawalBulkImport_USR_BULK_WITH.sql`
- `CaseImportMenu_Script.sql`
- `CaseImportLog_Script.sql`
- `CaseImportIhoReassignNotification_Script.sql`
- `CaseEmailDraft_Script.sql`
- `CalendarBlocksMenu_Script.sql`

## Dashboard stored procedures found in scripts

- `USP_SEHD_Dashboard_UpcomingHearings`
- `USP_SEHD_Dashboard_UpcomingConferences`
- `USP_SEHD_Dashboard_ComplianceOverdue`
- `USP_SEHD_Dashboard_UpcomingResolutionNoPHC`
- `USP_SEHD_Dashboard_DecisionDue`
- `USP_SEHD_Dashboard_Tasks`

## Legacy procedure/function inventory

- `usp_sehd_fld_data` is present as a legacy SQL script but no matching C# caller was identified in source.
- No SQL views were found in the accessible scripts.
- No SQL functions were found in the accessible scripts.
- No SQL triggers were found in the accessible scripts.
- Some scripts contain menu rows and coded event/lookup data rather than only schema objects.

## EF/object metadata

- 64 EF entity configuration classes map 64 `SEHD_`/application tables.
- 80 entity model source files.
- 11 EF migration source files.
- `SEHD_CASE_IMPORT_LOG_DETAIL.DetailedChanges` is a recent audit detail column and must exist in the deployed database before apply/import can use it.
- Coded event type 15 is seeded as `CASEIMPUPD` / `Case Updated By Case Import` in feature scripts.

## Indexes and constraints

- Dashboard indexes for case and case schedule filtering.
- Import log detail index on `LogId`.
- Unique reassignment-transition index.
- Core foreign keys for import log/user/case relationships.
- Historical constraints may have database-generated names that differ from EF fluent metadata; live catalog verification is required.

## Risk observations

- Idempotent deployment scripts may coexist with EF migration history and manual UAT scripts.
- Live database procedure/view/function definitions may differ from repository scripts.
- Stored procedures need parameter, result-set and call-path verification.
- No live execution plan or index-usage statistics was available.
- SQL Server catalog review is required for all object definitions, data types, row counts and deployed-feature differences.

## Live QA verification

Read-only catalog verification succeeded against `msdwvd-oatata01\DEVE16I1`, database `oat_sehd01_qa`:

- 66 user tables and 689 user-table columns.
- 25 foreign keys.
- 76 named indexes.
- 8 stored procedures.
- 0 views, 0 functions and 0 triggers.
- `SEHD_CASE_IMPORT_LOG_DETAIL.DetailedChanges` exists and is nullable `nvarchar`/`nvarchar(max)`.
