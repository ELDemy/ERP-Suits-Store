# INV-01 · Catalog

**Discussion draft.** Revisit this feature with the owner before coding. Implementation requires an approved [plan](../templates/PLAN.md).

A manager defines what the shop sells and rents, including sizes, colors and price types.

## Scope from the feature matrix

Categories, brands, colors, sizes, variants, codes, photos, purchase, wholesale, sale and rental prices. Suits, shoes, shirts, ties, belts and other accessories.

## Employee workflow

Create a product and its variants, attach photos and codes, set purchase, wholesale, sale and rental prices and make variants searchable.

## Responsibility and overlap

Own product and variant definitions. [INV-02 Stock](INV-02-stock.md) tracks quantities, [INV-03 Rental assets](INV-03-rental-assets.md) tracks physical rental pieces and [INV-04 Selection and scanning](INV-04-selection-and-scanning.md) searches them. [POS-02 Invoices](POS-02-invoices.md) preserves issued invoice prices.

Other briefs referencing this feature include [INV-04 Selection and scanning](INV-04-selection-and-scanning.md).

## Questions for the implementation discussion

Are codes unique per business, branch or variant? Which products can be sold and rented? Who changes prices?

## Example to validate with the owner

A price edit appears in future selections while a previously issued invoice retains its original amount.

[All features](README.md) · [Overlapping tasks](OVERLAPS.md) · [Business rules](../product/BUSINESS_RULES.md)
