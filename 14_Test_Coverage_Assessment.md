# 14 — Test Coverage Assessment

## Existing test project

- `SEHD.Services.Tests`, xUnit, EF Core InMemory.
- Not referenced by `SEHD.sln`.
- 5 test source files identified.

## Existing suites

- `CalendarBlockResolutionTests` — calendar block and resolution behavior.
- `CaseServiceReassignmentTests` — IHO reassignment detection and transition logic.
- `ConferenceServiceBusinessDateValidationTests` — weekends, holidays, closures and past-date rules.
- `ManagerIhoCapabilityTests` — manager/IHO eligibility and UI/role capability.
- `SehdCaseIhoReassignNotificationDuplicatePreventionTests` — duplicate IHO reassignment notification/index metadata.

## Coverage gaps

- No complete web/controller test project identified.
- No Playwright or browser automation project identified.
- No React frontend testing baseline because the current UI is Razor/jQuery.
- No SQL Server integration test project identified in source.
- No complete tests for import/withdrawal batch behavior.
- No complete tests for file traversal/upload/download security.
- No complete notice/template/document generation integration suite.
- No complete authorization matrix test suite.
- No test for every 114 Razor view/form field is identified.

## Required test strategy

1. Unit-test domain rules and state transitions.
2. Integration-test EF against SQL Server or SQL container; avoid InMemory-only as the sole proof.
3. Contract-test REST APIs using OpenAPI-generated or xUnit integration clients.
4. Playwright test critical journeys: login, dashboard, case search/edit, import, withdrawal, conference, notice, report and admin.
5. Add React Testing Library/Vitest for components once modernized.
6. Add approval/security tests for role restrictions and tenant/resource isolation.
7. Add import idempotency/double-submit tests.
8. Add document-generation, UNC/storage abstraction and email mock tests.
