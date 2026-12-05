# 15 — Technical Debt and Recommendations

## Critical

1. Live SQL Server schema/procedure definitions have not been catalog-verified.
2. Custom session/menu authorization should be replaced by claims/policies.
3. Audit filter insertion is disabled; import/case history still relies on domain-specific event writes.
4. Large batch imports are sequential and can double-submit from the browser until the UI guard is deployed.
5. Database feature changes are split across EF migrations and manual SQL scripts.
6. Shared UNC storage and legacy HTTP integrations are not fully cloud-portable.

## High

- Mixed MVC, AJAX and Razor architecture makes API contracts implicit.
- Two EF contexts represent legacy and modern data access paths.
- Several large service/controller methods combine all application concerns.
- SMTP, LDAP and file operations need timeouts, retries and async boundaries.
- Exception filter and log filter are incomplete.
- External Graph/Outlook integration has placeholder/feature-gated elements.
- Test project is outside the solution and browser/API test coverage is incomplete.

## Medium

- Standardize DTO names and nullability.
- Replace raw HTML string building where it can expose XSS.
- Remove or quarantine hard-coded database fallbacks and environment-specific URLs.
- Consolidate menu/resources and role tables into a clear authorization model.
- Add migrations for feature scripts and seed data.
- Add server-side pagination and sorting for grids/reports.
- Replace synchronous shared-drive operations with async/storage abstractions.

## Recommendations

- Build a modular ASP.NET Core backend before decomposing microservices.
- Define bounded contexts: Identity/Authorization, Case, Conference, Notice, Import/Withdrawal, Document, Reporting and Administration.
- Preserve existing SQL tables initially and create modern repositories/mappers.
- Introduce OpenAPI contracts and typed frontend clients.
- Introduce command/query separation for large workflows.
- Add idempotency keys for apply/import operations.
- Move slow notifications/document jobs to queues.
- Adopt migration-controlled SQL and database deployment gates.
- Run Playwright/E2E, integration and load tests during module parity validation.
