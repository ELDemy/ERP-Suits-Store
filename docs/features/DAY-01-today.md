# DAY-01 · Appointments

**Discussion draft.** Revisit this feature with the owner before coding. Implementation requires an approved [plan](../templates/PLAN.md).

An employee can answer “What do I need to prepare, hand out or receive today?” from one screen.

## Scope from the feature matrix

Dedicated المواعيد sidebar entry. Stack five groups on one scrollable page for fittings, deliveries to customers, returns from customers, laundry and tailoring. Open the date picker from the date above the list. Subdivide laundry and tailoring into إرسال and استلام, and include all scheduled work. Show overdue work, Needs Attention, completed visibility and links to the source records.

## Employee workflow

Open المواعيد from the sidebar. Show one continuous page with stacked sections for البروفات, التسليم للعملاء, الاستلام من العملاء, المغسلة and الخياط. Keep all five visible in the same scroll flow without a tab per appointment type. Tap the displayed date to choose a day and update the list. Under المغسلة and الخياط use separate إرسال and استلام subsections. Open a booking for customer visits or the relevant work order for laundry and tailoring.

## Phase 1 review decisions

**Owner decision** — The daily list is the only main view. Remove both tab labels. Center the previous day button, tappable date with calendar icon and next day button together above the groups. Keep this control inside the schedule. Pressing the date opens the calendar. Selecting a day returns to the five groups for that date. Preserve independent collapse choices.

**Approved** — Reuse the calendar with its booking counts in a scrollable dialog. Mirror the day arrows for reading direction. Cancel preserves the current date.

Each of the five daily groups collapses independently. Keep its header accessible while collapsed. Under both المغسلة and الخياط, each إرسال and استلام subsection also collapses independently. This gives staff five group controls and four subsection controls. Use a subtle neutral row treatment close to the workspace background, including the status chips.

Start with all groups and subsections expanded. Remember each choice for the session by group and direction. Reopening a parent restores its previous subsection choices. See the [approved review plan](../plans/phase-1-interface-review.md).

## Confirmed decisions (December 2026)

- Stages and dates are **line-level** (each item moves independently), so appointments reflect each item's scheduled dates (fitting, delivery, return, tailor send/receive, wash send/receive).

## Responsibility and overlap

Own grouping, filtering and navigation. [BKG-03 Booking schedules](BKG-03-appointments.md) supplies customer appointments, [OPS-01 Laundry](OPS-01-laundry.md) and [OPS-02 Tailoring](OPS-02-tailoring.md) supply their own scheduled work. [BKG-02](BKG-02-booking-profile.md) presents booking actions, [DAY-02](DAY-02-alerts.md) supplies alert reasons and [REP-01](REP-01-dashboard.md) owns management metrics.

Other briefs referencing this feature include [UX-02 Interface](UX-02-interface.md), [DAY-02 Alerts](DAY-02-alerts.md), [BKG-03 Appointments](BKG-03-appointments.md), [REP-01 Dashboard](REP-01-dashboard.md).

## Questions for the implementation discussion

All scheduled laundry and tailoring work appears. How should deadlines distinct from scheduled collection and repeated events be labeled within the two subsections?

Where do untimed and overdue entries appear? Does each group hide completed work by default?

## Example to validate with the owner

A fitting and handover on one day appear in their own groups. Completing only the fitting leaves delivery outstanding. A laundry return and tailoring deadline on that day appear under their relevant استلام subsections, and dispatches appear under إرسال without adding extra customer visits.

[All features](README.md) · [Overlapping tasks](OVERLAPS.md) · [Booking workflow and field map](../product/BOOKING_WORKFLOW.md)
