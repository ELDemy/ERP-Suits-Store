# INV-02 · Stock

**Discussion draft.** Revisit this feature with the owner before coding. Implementation requires an approved [plan](../templates/PLAN.md).

Staff can explain the available units and on-hand count of each variant at a branch, with every physical unit (sale, rental and accessories) individually barcoded.

## Scope from the feature matrix

Branch-level physical unit tracking where every unit (sale, rental and accessories) has its own unique barcode-format code, plus receipts, movements, adjustments, derived variant counts and low-stock alerts.

## Employee workflow

Record receipts, sales and authorized adjustments as traceable movements tied to individual barcoded units. Show derived available counts and flag low stock.

## Responsibility and overlap

Own stock movements and thresholds. [SUP-01 Suppliers](SUP-01-suppliers.md) initiates purchase receipts. [POS-01 Checkout](POS-01-checkout.md) initiates sale reductions. [INV-03 Rental assets](INV-03-rental-assets.md) owns rental pieces. Interbranch transfers are **not needed** (excluded from scope).

Other briefs referencing this feature include [SYS-02 Branches](SYS-02-branches.md), [INV-01 Catalog](INV-01-catalog.md), [INV-04 Selection and scanning](INV-04-selection-and-scanning.md), [POS-01 Checkout](POS-01-checkout.md), [SUP-01 Suppliers](SUP-01-suppliers.md), [SYN-01 Offline work](SYN-01-offline-work.md).

## Confirmed decisions (December 2026)

- **Every individual sale unit — including accessories —** gets a unique barcode-format code (same unit-code model as rentals), replacing uncoded quantity-only sale units. Barcodes are **unique per organization** (hard `UNIQUE (org_id, barcode)` on PostgreSQL, checked locally on entry), separate from invoice numbers; auto-generated codes use **`{CAT}-{VARIANT}{DD}{SSSSS}`** (2-digit zero-padded org-wide `device_num` `00..99` + 5-digit zero-padded sequence `00001..99999`, e.g., `SUIT-NV520200001`; no branch number needed).
- **Interbranch transfers are excluded** (no moving stock between branches workflow needed).
- **Offline conflicts (double-sale & rent-vs-sale):** If two offline devices sell the exact same barcoded unit (or rent vs sell it), keep both records on sync and flag a conflict for staff review (never reject a completed record or stall the outbox). Auto-barcodes use fixed-width `{CAT}-{VARIANT}{DD}{SSSSS}` (`UNIQUE (org_id, barcode)` on PostgreSQL) so distinct devices cannot collide.
- When adding multiple identical units (e.g., 5 blue long ties), staff can **scan** existing barcodes, **enter codes manually**, or **auto-generate** barcode-format codes for each unit (ready for future barcode scanner use).
- The catalog shows one card per variant with the available unit count; selecting the card lists the available unit codes to pick the exact unit(s).
- **Low-stock threshold scope (January 2027):** keep `low_stock_threshold` **per variant** (`product_variants.low_stock_threshold`) for v1, compared against the active branch's `available` unit count.

## Questions for the implementation discussion

Can quantity go negative? Who approves corrections?

## Example to validate with the owner

Receiving 5 units and selling 2 leaves 3 in that branch. A replay of the same sale does not remove two more.

[All features](README.md) · [Overlapping tasks](OVERLAPS.md) · [Business rules](../product/BUSINESS_RULES.md)
