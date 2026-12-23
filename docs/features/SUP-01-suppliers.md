# SUP-01 · Suppliers

**Discussion draft.** Revisit this feature with the owner before coding. Implementation requires an approved [plan](../templates/PLAN.md).

A purchasing employee can follow a supplier order through receiving and settlement.

## Scope from the feature matrix

Supplier profiles, purchase invoices, receiving, quantities, costs, payments, statements and balances.

## Employee workflow

Record supplier, invoice, quantities and cost. Confirm goods received, record payments and view the supplier statement and amount owed.

## Responsibility and overlap

Own supplier records, purchase documents and receiving decisions. [INV-02 Stock](INV-02-stock.md) records quantity movements. [PAY-01 Payments](PAY-01-payments.md) handles applicable payment entries and [FIN-02 Financial controls](FIN-02-financial-controls.md) reconciles payables. Purchase returns are undecided.

Other briefs referencing this feature include [INV-02 Stock](INV-02-stock.md), [FIN-02 Financial controls](FIN-02-financial-controls.md).

## Questions for the implementation discussion

Can receiving be partial or precede an invoice? How are discounts, extra costs and returns handled?

## Example to validate with the owner

Receiving the same confirmed document twice does not duplicate stock. A partial supplier payment leaves the remaining balance visible.

[All features](README.md) · [Overlapping tasks](OVERLAPS.md) · [Business rules](../product/BUSINESS_RULES.md)
