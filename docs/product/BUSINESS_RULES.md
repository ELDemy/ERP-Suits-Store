# Business rules and policy questions

These constraints apply across features. A proposed implementation detail remains subject to the feature discussion.

## Agreed constraints

- Keep one organization's users, local records, files, identifiers, reports and queued writes isolated from other organizations. Check branch access and action permissions independently.
- Treat product, variant and individual physical unit as distinct concepts. **Every physical unit (both sale and rental)** gets its own unique barcode-format code (entered manually, scanned when available, or auto-generated so a barcode scanner can be added later). The catalog displays one card per variant showing the available quantity; selecting it displays the available unit codes to pick from. Products carry an `is_rentable` flag and are archived instead of hard-deleted.
- Bookings and sales are separate with separate invoices and **no mixed lines** (each order is strictly one type).
- Assign the **exact physical piece at booking or purchase time** (not deferred).
- Track order stages and dates at the **line level** (each item moves independently). Sale orders support the same optional steps as rentals except the customer return date and post-return washing. Rental conflict blocking (`blocked_to`) runs through the **return-from-wash date** (default: return date + 2 days — day +1 wash send, day +2 return from wash).
- Reject a known overlap locally while entering a booking. If two offline devices book the same physical piece for overlapping dates anyway, **keep both bookings and flag a conflict** (no "last one wins" for bookings; no server database constraint rejecting overlaps).
- The whole app must work fully offline (online is an advantage, not a requirement), including editing roles and prices.
- A cashier can be allowed to give discounts, refund, and cancel orders; the owner controls this access.
- Tailoring and washing have no supplier accounts.
- Preserve scheduled appointments and actual completion separately. A fitting, preparation status, item location, settlement and reservation status can change independently.
- Keep receipt, advance against price and refundable security deposit distinguishable. Use exact amounts and record payment method, employee and branch. A correction preserves the original entry, actor, time and reason. No destructive financial deletion.
- Keep original paper invoice references separate from new digital invoice numbering. Preserve historical prices on existing transactions.
- Respect promotional consent and provide individual review before WhatsApp sharing. A reminder or message draft does not authorize automatic sending.
- Preserve digits `0123456789`, leading zeroes and readable mixed-direction identifiers. Display branch-local business dates consistently.

## Questions to resolve with the owner

| Before working on | Ask about |
| --- | --- |
| Organizations and access | Hosting model, role overrides, cross-branch visibility, shared PCs, first login, offline session expiry, revocation and account switching with unsent work |
| Customers and imports | Duplicate customers, shared phone numbers, required fields, photo retention, legacy flags, missing dates and balances |
| Scheduling | Opening hours, date-only sorting, time zone, same-day turnaround, cleaning buffer, date overlap boundaries, late returns, rescheduling and cancellation |
| Stock | Negative stock, transfer authorization, bundles, mixed sale and rental carts, whether a rental piece can later be sold |
| Handover | Required checklist, partial delivery or return, missing or damaged pieces, deposit deductions, outstanding balance on closure |
| Finance | Branch invoice numbering offline, discounts, tax, rounding, reversals, allocation, shift cutoff, discrepancies, offline closing and reconciliation |
| Synchronization | Conflicting updates, who resolves exceptions, failed files, recovery after device loss and audit of manual resolutions |
| Reporting and operation | Profit and commission formulas, due-date alerts, reporting period, recovery objectives, backup frequency and export formats |

Only raise questions relevant to the current task. Record the owner's answers in the feature brief. Update this document where a decision affects multiple features.
