# 11 — Security Assessment

## Authentication

- Custom LDAP-backed login is the primary authentication mechanism.
- Session cookies are HTTP-only and secure with eight-hour idle timeout.
- There is no ASP.NET Core Identity implementation or role claims authorization in the main source path.
- Modernization should replace custom session authorization with ASP.NET Core cookie/JWT/claims as approved, backed by centralized policies.

## Authorization

- `BaseController.OnActionExecuting` performs restricted-action checks from the serialized menu list.
- Additional role checks exist in some conference/manage paths.
- Authorization is inconsistent across controller/service layers and relies on menu-list state.
- Require server-side resource/action policies for every endpoint and test denial paths.

## Input and output risks

- Razor should continue escaping dynamic HTML; inspect all `Html.Raw`, `@Html.Raw`, JavaScript template strings and raw file names.
- JQuery-generated HTML and user data should use escaping/DOM APIs to prevent XSS.
- Import values are server-revalidated, but file/Excel inputs should have strict extension, size and cell limits.
- Shared-drive paths require canonicalization and protected-root checks.
- Add CSRF anti-forgery protection to all state-changing MVC/Ajax endpoints or use SameSite cookie protections plus API anti-CSRF design.

## SQL security

- EF Core parameterizes LINQ queries.
- Raw SQL should use parameters, never concatenated user values.
- Dashboard procedure parameters and returned datasets require allow-listing and explicit DTO mapping.

## Secrets and configuration

- Do not commit database credentials or SMTP tokens.
- Verify `appsettings*.json` and `web.config` contain no deploy-specific secrets in source-controlled or published artifacts.
- Use environment/secret stores and Key Vault-style externalization for future cloud deployment.

## File security

- UNC shared-drive helpers should enforce allowed roots and reject traversal.
- File names should be sanitized for storage and download; verify content types and malware/size controls.
- PDF/DOCX/XLSX conversion libraries should be isolated and bounded for hostile input.

## Integration security

- LDAP TLS/LDAPS settings should be configured and certificates validated.
- SMTP credentials/tls state should be explicitly reviewed.
- Microsoft Graph/Outlook should use managed identity or secure registered credentials in a modern deployment.
- Legacy `WebAPI_URL` calls require TLS, authentication, timeout and response validation.

## Logging and audit

- Activity/error logs exist in database and rolling files.
- Audit filter insertion is disabled/commented out.
- Centralized audit schema should capture actor, action, resource, before/after values and request correlation.
- Avoid logging passwords, tokens or full sensitive documents.

## Recommendations

1. Claims-based authentication and policy authorization.
2. Secure anti-forgery and SameSite cookies.
3. Centralized audit implementation.
4. Secret externalization and TLS verification.
5. Parameterized SQL and strict file-path validation.
6. Security headers and upload-size/mime controls.
