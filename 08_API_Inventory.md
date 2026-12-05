# 08 — API Inventory

## Route style

The application has 258 estimated public/action signatures across 18 controller source files. It uses MVC routes returning Razor views and AJAX/JSON responses, rather than a consistent REST API contract. No OpenAPI/Swagger inventory is configured in source as a complete external contract.

## Authentication and login

- `GET/POST Login/Index`, `Login/ValidateLogin`, `Login/Logout`
- `POST Home/Login`, `GET Home/Logout`
- `GET Home/NotFound`, `GET Home/NotAuthorized`

## Dashboard/case enquiry

- `Dashboard/Index`, `NewDashboard`, `SODashBoard`, `CaseEnquiry`, `Dashboard`, `Manage`, `Service`, `Email`, `FAQ`, `MailMergeNew`
- `CaseRegistrationProcess/SearchCasesJson`
- `CaseRegistrationProcess/GetCaseWiseDetail`
- `Conference/GetCalendarEvents`, conference calendar block actions

## Case registration/details

- `GET/POST CaseRegistrationProcess/NewCaseSearch`
- `POST CaseRegistrationProcess/NewCase`
- `POST SaveCaseSchedule`, `SaveCaseExtension`, `SaveCaseAccessPermission`, `RevokeCaseAccessPermission`
- `POST AddDoeAttorney`, `EditDoeAttorney`
- `POST ReopenCaseByCaseNumber`, `DeleteCaseByCaseNumber`
- `POST CalculateCompliance`, `DeleteCaseSchedule`, `AdjournCaseSchedule`
- `GET GetAllSchoolDistricts`, `GetAllIho`, `ValidateCaseNumber`
- `POST SaveCaseNote`, case close/reopen/delete and file attachment endpoints where implemented in controllers

## Case import

- `POST /CaseImport/ValidateCaseImports`
- `POST /CaseImport/ApplyCaseImports`
- `GET /CaseImport/GetCaseImportLogs`
- `GET /CaseImport/GetCaseImportLogDetails?logId=...`

## Case withdrawal

- `POST /CaseWithdrawal/ValidateWithdrawals`
- `POST /CaseWithdrawal/ApplyWithdrawals`
- `POST /CaseWithdrawal/ApplyManualWithdrawals`
- `GET /CaseWithdrawal/GetWithdrawalHistory`
- `GET /CaseWithdrawal/DownloadWithdrawalTemplate`

## Conference

- Conference add/edit/delete/list actions.
- Calendar event retrieval/conflict validation.
- Participant add/remove and outcome updates.
- Attachment upload/download and conference email draft/send endpoints.

## Operations/notices

- Notice send, preview, receive, PDF generation and email-history actions.
- Attachment and case draft/work-product actions.
- Queue/list/search endpoints.

## Admin/manage

- Users/add/edit/modify, roles/resources and notices.
- Email templates and notifications.
- Counsel firms/counselors, settlements, IHO approval/assignment/reassignment.
- District, school year, holiday and calendar block CRUD.
- Security/menu resource operations.

## Reports/mail merge/files

- Report MVC views and export actions.
- Word/PDF generation and mail-merge downloads.
- Case Excel export.
- Folder/case-file list/create/upload/rename/delete/download actions.

## API quality findings

- Routes and DTO contracts should be migrated to RESTful resource endpoints in the replacement.
- Add server validation, explicit status codes, problem-details responses and cancellation tokens.
- Remove client-trusted IDs from apply/import payloads or revalidate every lookup server-side.
- Standardize authentication/authorization with claims and policies.
- Eliminate session reads inside every data operation where JWT/cookie identity can provide user context.
- Preserve existing route aliases temporarily during migration to avoid regression.
