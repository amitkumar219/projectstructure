# 07 — Business Rules and Workflows

## Authentication

1. A user must authenticate through the login flow before protected MVC/AJAX actions execute.
2. LDAP is used for NYC-domain credential verification and profile lookup.
3. The session stores the serialized user, role and restricted-menu context.
4. Protected and restricted actions return a redirect or HTTP 403-style behavior depending on the caller.
5. Sessions are configured for an eight-hour idle timeout.

## Case create/update

- A case number is unique and is validated during case creation/search workflows.
- Case updates are compared against original EF values to identify changed fields.
- Text whitespace-only differences are normalized and do not produce meaningful field history.
- Date, lookup and boolean values use type-aware original/current value comparison.
- Field changes are converted to old/new display text for “View Changes”.
- Only genuinely changed fields are logged as field-level history.
- IHO reassignment is separated from a no-op IHO re-import.
- Reassignment notifications are restricted to an existing IHO → different non-empty new IHO transition.
- Duplicate IHO reassignment notifications are prevented by transition metadata/index logic.
- Compliance dates are recalculated after controlling dates/amendment changes in relevant workflows.

## Case import

- Excel/XLS/XLSX input is parsed in the browser with SheetJS.
- Server-side validation rechecks all rows and does not trust client-found/classification values.
- Valid existing cases are updated; valid missing cases are inserted according to the model.
- One batch creates a batch import log plus one detail row per input row.
- Updated detail rows distinguish consolidated columns (`Updated columns: …`) from the full field-level old/new text.
- Full field-level old/new text is stored separately in `DetailedChanges` for updated rows.
- The UI for import history remains a consolidated Case Inserted / Case Updated / Error summary and must not expose per-row details in its existing popup.
- A case import update creates a distinct coded event type 15: `Case Updated By Case Import`.
- Inserted imported cases create the existing created event type 1 path.
- Multiple fields in the same one-row import update must be represented in one consolidated `EvtDesc` and one history event.
- Import/apply requests must have an in-flight UI guard to prevent repeated submission.
- Existing duplicate historical events are audit evidence and should not be silently deleted without approval.

## Case history

- Manual case edits use the existing field-change parser and “View Changes” popup.
- Case import field changes reuse the same sentence format and parser.
- `EVT_DESC` stores a semicolon-separated audit string for a history event.
- `EVT_DETAILS` identifies the event category.
- `EVT_CASE_ID` joins case events to a case for case-history queries.

## Conference

- Conference data is subject to business-date validation.
- Saturdays/Sundays and holidays/office closures are handled before scheduling.
- Past dates and invalid IHO availability are rejected in server logic.
- Calendar blocks and settlement schedules are resolved through dedicated helpers.
- Conference attachments, email drafts and ICS/outlook integration are separate workflows.

## Notice/mail merge

- Notice templates contain header/field mappings and reusable resources.
- PDF/Word generation and mail merge require user context, case data and template placeholders.
- Emails, attachments and case event history are linked to notice/letter records where available.
- Redacted PDF and preview flows are separate from final send/export.

## Case withdrawal

- Manual and bulk withdrawals require a withdrawal reason and date.
- Bulk rows are validated separately and produce row-level status/messages.
- Existing and missing cases produce predictable applied/skipped/failed detail outcomes.

## Document management

- Case folders map to UNC/shared storage and are protected against invalid path/traversal.
- Upload/download/rename/delete operations must preserve case-folder boundaries.
- Draft work products may be stored in folders and/or database draft records.

## Reports

- Dashboard report procedures use SQL Server data and role/user filters.
- Report results are date-, district-, IHO-, status- and task-sensitive where supported by existing procedures.

## Administrative rules

- Users and resources are role-controlled.
- Holidays, school years, districts, counselors and counsel firms are maintained through manage screens.
- Menu resources and restricted actions are database-backed.

## Error/transaction behavior

- Case import commits the case update and import log through the existing EF transaction/context behavior.
- History event save errors are isolated from case-data success in the import path.
- Notification failures are logged and do not necessarily roll back the underlying case update.
- File storage and database operations are not one distributed transaction; failures require compensating/reconciliation handling in the modernization.
