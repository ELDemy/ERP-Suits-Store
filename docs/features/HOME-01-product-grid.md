# HOME-01 · Product grid

**Discussion draft.** Home, search and filters are confirmed. Discuss the remaining interactions before approving an [implementation plan](../templates/PLAN.md).

## Scope from the feature matrix

The landing page displays a searchable, filterable product grid. Keep browsing separate from inventory administration and checkout.

## Employee workflow

Open الرئيسية at launch. Search for a product and narrow the results using filters. Open a matching card on its dedicated product details screen. Keep the search specific to products, independent of any future global search.

## Responsibility and overlap

Home owns grid presentation and current search and filter selections. Reuse inventory search with [INV-04](INV-04-selection-and-scanning.md). Read product information from [INV-01](INV-01-catalog.md), branch quantities from [INV-02](INV-02-stock.md) and physical pieces from [INV-03](INV-03-rental-assets.md). Only [RNT-01](RNT-01-availability.md) can determine availability for a requested rental interval. Browsing never writes a sale, reservation or stock adjustment.

Home and product details are for browsing. [POS-01 Cashier](POS-01-checkout.md) opens a separate search and selection screen when adding products. [DAY-01](DAY-01-today.md) is the appointments destination.

## Questions for the implementation discussion

- Should each card represent a product, size and color variant, or individual rental piece?
- Which fields belong on the card and dedicated details screen?
- Proposed search fields are name and code. Proposed filters are category, brand, size, color, sale or rental and availability. Which belong in the first review?
- Should filters and scroll position survive navigation? Use fictional products in the Windows proposal preview.

## Example to validate with the owner

Search for a suit, select size 52 and narrow the color. Clear the color and retain the size and query. Show a clear way to reset filters when nothing matches. Stock, bookings and payments remain unchanged.

[All features](README.md) · [Overlapping tasks](OVERLAPS.md) · [Phase 1 draft](../plans/phase-1-foundation.md)
