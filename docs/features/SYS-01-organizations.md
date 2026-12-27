# SYS-01 · Organizations

**Discussion draft.** Revisit this feature with the owner before coding. Implementation requires an approved [plan](../templates/PLAN.md).

A store owner can run the same ERP as another business without sharing staff, records or branding.

## Scope from the feature matrix

Separate business data, configurable name, logo, palette, settings, currency, locale, invoice identity and feature availability. Five Star is the first configuration.

## Employee workflow

Select the business context and load its identity, currency, default language and enabled features. Apply that context before opening any branch or reading cached records.

## Responsibility and overlap

Own the organization boundary and brand configuration. [SYS-02 Branches](SYS-02-branches.md) manages branches within it. [UX-02 Interface](UX-02-interface.md) renders the brand. [ACC-02 Employees and permissions](ACC-02-employees-and-permissions.md) grants actions inside the boundary. Licensing and branded builds remain open.

Other briefs referencing this feature include [UX-02 Interface](UX-02-interface.md), [SYS-03 Settings](SYS-03-settings.md).

## Confirmed decisions (December 2026)

- **No multi-org employees:** each employee belongs to a single organization only.

## Questions for the implementation discussion

Keep current application identifiers during development. Decide the commercial product name and installed identity before distribution. Keep organization branding configurable.

Who provisions new businesses? What happens to pending work on a sign-out or account switch?

## Example to validate with the owner

Switch between two sample businesses using the same invoice number. Each sees only its own records, logo and queued files.

[All features](README.md) · [Overlapping tasks](OVERLAPS.md) · [Business rules](../product/BUSINESS_RULES.md)
