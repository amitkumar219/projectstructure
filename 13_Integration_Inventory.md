# 13 — Integration Inventory

## LDAP

- `LDAPS://ldaps.nycid.nycnet:636`-style directory integration.
- Used for login validation and NYC identity/profile lookup.
- Modern implementation: provider interface, certificate validation, timeout and user mapping policy.

## SMTP/email

- Internal relay `doittsmtp.nycnet`, normally port 25.
- Used for IHO reassignment notices, conference invitations, notice/email workflows and template notifications.
- Modern implementation: email service interface, retry/queue policy, HTML sanitization and attachment metadata validation.

## Microsoft Graph/Outlook

- Azure Identity/Microsoft Graph packages are referenced.
- Conference calendar and Outlook integration code exists.
- Feature/placeholder flags require runtime verification.
- Modern implementation: external provider interface, OAuth configuration and explicit feature toggles.

## Legacy HTTP API

- `WebAPI_URL` is used in `SEHDCaseController` create/update operations.
- Modern implementation: replace with internal ASP.NET Core API calls or migration adapter, with TLS/auth/timeout/result validation.

## Shared UNC storage

- Case files and work products are stored on shared paths (CMS_Cases-style areas).
- Protected-path and traversal logic exists in web utilities.
- Modern implementation: storage abstraction and cloud-blob-ready interface, with migration utilities for existing UNC content.

## PDF/Word/Excel

- iText/PDFSharp/SautinSoft/GrapeCity/EPPlus/Excel libraries process notices and case documents.
- Modern implementation: isolated document service, bounded jobs, template versioning and malware size/type controls.

## SQL Server

- Primary transactional and reporting database integration.
- EF Core and direct procedures/raw SQL are both used.
- Modern implementation: EF/Dapper mixed data access policy, stored-procedure migration plan and SQL migrations.

## Calendar/FullCalendar

- Browser FullCalendar integration consumes case/conference/calendar-block endpoints.
- Modern implementation: React calendar component, typed APIs and timezone rules.
