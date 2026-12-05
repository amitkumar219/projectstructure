# 03 — Module and Screen Inventory

## Inventory summary

- 114 source `.cshtml` files: 112 module/shared views plus `_ViewStart` and `_ViewImports`.
- 38 JavaScript source files under `SEHD/wwwroot/js`.
- 17 endpoint controller source files plus `BaseController`.

## Screen inventory

| Module | Screens/partials | Key purpose |
|---|---|---|
| Login | `Login/Index`, `Home/Index` | LDAP login, logout and landing |
| Dashboard | 12 Dashboard folder views plus shared working-draft partials | Role-sensitive dashboards, calendars, enquiry, drafts and work products |
| Case Import | `CaseImport/CaseImport` | XLS/XLSX preview, validation, apply and import history |
| Case Withdrawal | `CaseWithdrawal/WithdrawCase` | Manual/bulk withdrawal, templates and history |
| Case Registration | `NewCaseSearch`, `NewCase`, `PDFReduction` | Search/create/edit case, PDF reduction |
| Case Details | `SEHDCase/GetCaseDetailsAsync` and shared case partials | Full case tabs, events, documents, notes and permissions |
| Conferences | `Conference/AddConference`, `_AddConferencePartial`, history partial | Conference creation/calendar, outcomes and history |
| Operations | 15 views | Queue, notices, mail, case details, send/preview and drafts |
| Reports | 12 views across `Report`/`Reports` | Compliance, hearings, resolutions, decisions, settlements and IHO load |
| Admin | 13 views | Users, resources, templates, calendar, notifications |
| Manage | 19 views | Counsel, firms, settlements, IHO assignment, districts, security, school years, holidays and calendar blocks |
| Notice Templates | `NoticeTemplate/*`, `Service/*` | Template creation/edit/preview/download |
| Mail Merge | `Dashboard/MailMergeNew` and related controller actions | Merge letters/documents and Excel exports |
| Home | `Index`, `NotAuthorized`, `NotFound` | Landing/error/not-authorized states |

## Key shared views

- `_UserLayout`, `_AuthLayout`, `_header`, `_footer`
- `_CaseSchedules`, `_Extensions`, `_Amendments`, `_Attachements`
- `_CaseNoteDetails`, `_CaseAccess`, `_ConferenceHistory`, `_CaseHistory`/`CaseHistory`, `_SendNotices`, `_PreviewNotice`, `_EmailNoticeDetails`
- `_AddSearchElement`, `_EditSearchElement`, `_CounselorDetails`, `_CounselFirmDetails`

## Case details tabs/work areas

The case detail screen dynamically combines case data and partials into:

- Case Details
- Calendar
- Amendments and Extensions
- Case Notes
- The Record/attachments
- Drafts/Work Product
- Case History
- Conference History
- Notice
- Permissions
- Conditional SET/SETSS work areas

## Shared JavaScript areas

- Case details: `casedetails.js`, `CaseRegistrationProcess/caseRegistrationProcess.js`, validation.js.
- Case import: `CaseImport/caseImport.js`.
- Case withdrawal: `CaseWithdrawal/caseWithdrawalBulkUpload.js`.
- Manage/admin: multiple module-local JavaScript files.
- Draft/work-product: `draftsworkproduct.js`.
- Live case search: `live-search.js` or module script.
- FullCalendar and conference UI in dashboard/conference views.

## Role-sensitive navigation

- Role menu resources are loaded from database-backed user/menu structures.
- Restricted controller/actions are checked in `BaseController` against `RestrictedMenuList`.
- Admin/Manage screens require resource/role grants.
- Hearing Officer and Settlement Officer dashboards vary from operations/admin dashboards.

## Acceptance baseline

The replacement must preserve each source view’s route, purpose and business action or explicitly document that the runtime route is legacy/deactivated and out of scope.
