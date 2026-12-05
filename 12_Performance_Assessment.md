# 12 — Performance Assessment

## Source findings

- Large controllers/services combine queries, validation, persistence and external notifications in a single request.
- `ApplyCaseImports` processes each Excel row sequentially and performs EF lookups/save changes per row.
- Case import calls `_context.SaveChanges()` per row; batch size may be improved with bounded per-case transactions and bulk operations.
- Dashboard/report paths may execute stored procedures and return complete datasets before client-side filtering.
- EF change tracking and case entity graphs may retain many entities during large operations.
- Live case search has race/update and uncached query risks identified in repository logs/memory; server debouncing and cancellation are needed.
- Shared UNC operations depend on network storage latency and can block web threads during synchronous file operations.
- Upload limits are large and document/PDF processing can be CPU-intensive.
- Some `FirstOrDefault` queries lack `OrderBy` and may be unpredictable in production.

## Recommended measurements

- Establish baseline for dashboard procedures, case search, case details, import and withdrawal batch sizes.
- Record P50/P95/P99, database duration, external SMTP duration and file-storage duration.
- Measure memory and EF change-tracker growth for 100/500/2,000-row imports.
- Review SQL plans for dashboard filters and case-number lookups.

## Implementation recommendations

- Use paginated server-side APIs and server-side sorting/filtering.
- Add indexes for actual live query predicates and EF foreign keys.
- Use `AsNoTracking` for reads and projection DTOs.
- Batch import validation and persistence where referential integrity permits.
- Keep sequential `SaveChanges` only when per-row import audit semantics require it; consider bounded unit-of-work transactions.
- Use async I/O and bounded cancellation for SMTP, Graph and file operations.
- Move slow document conversion to queued background processing when reliability permits.
- Externalize shared-drive storage behind an abstraction and consider blob/object storage readiness.
- Add output and response caching only for immutable lookup data.
- Add health checks and distributed tracing for SQL, LDAP, SMTP and file shares.
