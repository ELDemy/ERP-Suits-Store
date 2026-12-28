# Product requirements

## Purpose

Build an offline-first commercial ERP for businesses selling and renting suits and accessories. Five Star is the first client. The product must keep the quick booking workflow staff already know while supporting item-level availability, payments, branch operations and financial review.

Complete ERP targets Windows, Android and Linux. Arabic is the initial interface language, with English available from launch. Both use Western digits `0123456789`. Other generated Flutter platform folders do not imply release support. Whether Linux ships with full device-integration parity or serves primarily for Linux desktop testing should be confirmed before feature-specific integrations.

## Outcomes

- A cashier can find or create a customer, choose pieces, agree dates, record an advance and retain the invoice in one booking workflow.
- A colleague can open today's work, find the right booking and complete just the current stage.
- A manager can locate a particular suit, identify its holder, condition, availability, past rentals and earnings.
- An owner can reconcile cash, inspect corrections and compare authorized branches.
- A store can continue work during a connection or power outage on a provisioned device. Another device can only see changes that have reached it.
- A second business can use the same codebase with separate data, branding, users and configuration.

## People and access

These starting roles describe typical duties. Confirm each action in the feature discussion. Permissions are configurable by role, employee and branch. The precedence of individual overrides needs agreement.

| Role | Typical scope | Work |
| --- | --- | --- |
| Owner · المالك | All branches of one organization | Permissions, finances, payroll, reports and staff oversight |
| General manager · المدير العام | Assigned branches | Compare performance, manage teams and operations |
| Branch manager · مدير الفرع | Assigned branch | Inventory, staff, daily operations and cash closing |
| Cashier · الكاشير | Authorized branch and actions | Customers, bookings, sales, payments, preparation, handovers and returns |

The employee landing page is the [product grid](../features/HOME-01-product-grid.md) with search and filters. [Appointments](../features/DAY-01-today.md) have a dedicated sidebar entry with a calendar opened from the date above five stacked groups. Laundry and tailoring each have send and receive subsections. Financial analytics are separately permissioned. Customer records describe people being served. Customer login is outside the current scope.

## Release acceptance

Use [the feature matrix](FEATURE_MATRIX.md) as the scope inventory. Revisit each feature with the owner before implementation. Demonstrate a complete sale and rental from entry to settlement, verify employee and organization isolation, reconcile imported records, test offline recovery and prove a backup can be restored before handover. Agree acceptance examples and measurable performance targets with the owner using realistic synthetic volumes.

The original proposal, store workflow and previous discussions inform the scope. The local proposal files are ignored by Git. The tracked docs carry the requirements needed by a fresh checkout. Commercial pricing, contract deadlines and software licensing terms are separate from engineering acceptance.
