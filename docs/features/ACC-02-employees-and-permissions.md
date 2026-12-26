# ACC-02 · Employees and permissions

**Discussion draft.** Revisit this feature with the owner before coding. Implementation requires an approved [plan](../templates/PLAN.md).

The owner delegates specific actions at specific branches without granting every employee full access.

## Scope from the feature matrix

Create, edit, activate and deactivate staff. Four starting roles, employee overrides, branch access, screen and action permissions, discount controls and activity history.

## Employee workflow

Create or deactivate staff, assign one of the four starting roles and branch access, then configure permitted actions. Check authorization when an action runs, including through a direct route.

## Responsibility and overlap

Own grants and employee access history. [ACC-01 Authentication](ACC-01-authentication.md) identifies the user. [POS-01 Checkout](POS-01-checkout.md) applies discount authorization. [FIN-02 Financial controls](FIN-02-financial-controls.md) preserves the details of financial corrections.

Other briefs referencing this feature include [SYS-01 Organizations](SYS-01-organizations.md), [SYS-02 Branches](SYS-02-branches.md), [ACC-01 Authentication](ACC-01-authentication.md), [HR-01 Payroll](HR-01-payroll.md).

## Confirmed decisions (December 2026)

- A cashier **can** be allowed to give discounts, refund, and cancel orders. The owner controls this access.
- Roles must be editable while offline.
- Open/deferred: what happens on sync to actions taken by a disabled account or removed permission while offline.

## Questions for the implementation discussion

How do per-employee exceptions interact with role defaults? Who can edit their own access or deactivate another manager? What else must a cashier not do?

## Example to validate with the owner

A cashier allowed to sell but denied discounts cannot submit a discounted checkout through any entry point.

[All features](README.md) · [Overlapping tasks](OVERLAPS.md) · [Business rules](../product/BUSINESS_RULES.md)
