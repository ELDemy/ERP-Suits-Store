# INV-04 · Selection and scanning

**Discussion draft.** Revisit this feature with the owner before coding. Implementation requires an approved [plan](../templates/PLAN.md).

The cashier can choose the correct product or individual suit quickly.

## Scope from the feature matrix

Search and select products and pieces. Android camera barcode and QR lookup with code, photo and prices.

## Employee workflow

Search by text or code, or scan a barcode or QR code on Android. Inspect photo, size, prices and availability. Return the exact selection to the calling screen.

## Responsibility and overlap

Own the picker and scan experience. Share catalog lookup with [HOME-01](HOME-01-product-grid.md), which owns its grid and filter state. [INV-01 Catalog](INV-01-catalog.md) supplies variants, [INV-02 Stock](INV-02-stock.md) quantities, [INV-03 Rental assets](INV-03-rental-assets.md) physical codes and [RNT-01 Availability](RNT-01-availability.md) date availability. [BKG-01 Booking entry](BKG-01-booking-entry.md) and [POS-01 Checkout](POS-01-checkout.md) decide how to add the selection.

Other briefs referencing this feature include [BKG-01 Booking entry](BKG-01-booking-entry.md), [INV-01 Catalog](INV-01-catalog.md).

## Shared preview controls

The dedicated picker shares Home's [product cards, quick category and rental chips and filter dialog](HOME-01-product-grid.md). Allow multiple categories and sizes. The chips reflect applied dialog categories. Each screen keeps its own search and filters. The picker toggles products and returns the confirmed choices to Cashier. Changing filters or copying a code preserves the current product selection.

## Confirmed decisions (December 2026 – January 2027)

- Selecting a catalog card (which shows total available quantity for that variant) displays the **available unique unit codes** so staff select the exact physical unit(s) being sold or booked.
- Unit codes use a barcode-compatible format so a barcode scanner can be added seamlessly later.
- **Camera scanning deferred (January 2027):** Android camera barcode/QR scanning is deferred to a later phase. Phase 4 keeps text/manual barcode lookup (which also supports USB keyboard-wedge scanners on Windows).
- **Cashier picker wiring deferred to Phase 5 (January 2027):** wiring the Cashier product picker (`INV-04`) to live Drift is deferred until **Phase 5 (First booking workflow)** alongside checkout/booking entry.

## Questions for the implementation discussion

Cashier uses a dedicated search and product selection screen. How should selectable variants and individual rental pieces appear? Which Windows scanner hardware is used? What happens on repeat scans?

## Example to validate with the owner

An unknown scan gives a recoverable message. A valid rental code returns one specific piece without reserving it merely by viewing it.

[All features](README.md) · [Overlapping tasks](OVERLAPS.md) · [Business rules](../product/BUSINESS_RULES.md)
