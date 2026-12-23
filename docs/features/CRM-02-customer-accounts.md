# CRM-02 · Customer accounts

**Discussion draft.** Revisit this feature with the owner before coding. Implementation requires an approved [plan](../templates/PLAN.md).

Staff can explain what a customer owes and which receipts reduced the balance.

## Scope from the feature matrix

Balances, outstanding amounts, partial collections and detailed account statements.

## Employee workflow

Open a statement from the profile, review charges and allocations, initiate a collection and refresh the outstanding amount once recorded.

## Responsibility and overlap

Own the customer-facing balance view. [PAY-01 Payments](PAY-01-payments.md) records collections. [POS-02 Invoices](POS-02-invoices.md) provides invoice references. [FIN-02 Financial controls](FIN-02-financial-controls.md) owns financial corrections. [CRM-01 Customers](CRM-01-customers.md) owns contact details.

Other briefs referencing this feature include [CRM-01 Customers](CRM-01-customers.md), [PAY-01 Payments](PAY-01-payments.md), [FIN-02 Financial controls](FIN-02-financial-controls.md).

## Questions for the implementation discussion

How are credits and unapplied amounts shown? Who can view a full statement across branches?

## Example to validate with the owner

For a 1,000 charge and two allocated payments of 300 and 200, the statement shows 500 due and both receipts once.

[All features](README.md) · [Overlapping tasks](OVERLAPS.md) · [Business rules](../product/BUSINESS_RULES.md)
