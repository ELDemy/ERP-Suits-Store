# INV-02 · Stock

**Discussion draft.** Revisit this feature with the owner before coding. Implementation requires an approved [plan](../templates/PLAN.md).

Staff can explain the on-hand sale quantity of each variant at a branch.

## Scope from the feature matrix

Branch-level sale quantities, receipts, movements, adjustments, low-stock alerts and separation from individually tracked rental pieces.

## Employee workflow

Record receipts, sales and authorized adjustments as traceable movements. Show resulting quantity and flag low stock. Keep rental pieces separate.

## Responsibility and overlap

Own stock movements and thresholds. [SUP-01 Suppliers](SUP-01-suppliers.md) initiates purchase receipts. [POS-01 Checkout](POS-01-checkout.md) initiates sale reductions. [INV-03 Rental assets](INV-03-rental-assets.md) owns rental pieces. Interbranch transfers remain to confirm.

Other briefs referencing this feature include [SYS-02 Branches](SYS-02-branches.md), [INV-01 Catalog](INV-01-catalog.md), [INV-04 Selection and scanning](INV-04-selection-and-scanning.md), [POS-01 Checkout](POS-01-checkout.md), [SUP-01 Suppliers](SUP-01-suppliers.md), [SYN-01 Offline work](SYN-01-offline-work.md).

## Confirmed decisions (December 2026)

- **Every individual sale unit** also gets a unique barcode-format code (same unit-code model as rentals), replacing uncoded quantity-only sale units.
- When adding multiple identical units (e.g., 5 blue long ties), staff can **scan** existing barcodes, **enter codes manually**, or **auto-generate** barcode-format codes for each unit (ready for future barcode scanner use).
- The catalog shows one card per variant with the available unit count; selecting the card lists the available unit codes to pick the exact unit(s).

## Questions for the implementation discussion

Can quantity go negative? Who approves corrections? Are thresholds branch-specific and are transfers needed?

## Example to validate with the owner

Receiving 5 units and selling 2 leaves 3 in that branch. A replay of the same sale does not remove two more.

[All features](README.md) · [Overlapping tasks](OVERLAPS.md) · [Business rules](../product/BUSINESS_RULES.md)
