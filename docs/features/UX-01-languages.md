# UX-01 · Languages

**Discussion draft.** Revisit this feature with the owner before coding. Implementation requires an approved [plan](../templates/PLAN.md).

Staff can switch between Arabic and English while keeping the same booking and recognizable numbers.

## Scope from the feature matrix

Arabic-first RTL, English LTR, language switching, Western digits in both, localized dates, times, EGP, measurements, identifiers and PDFs.

## Employee workflow

Load Arabic first, switch reading direction and format dates, money and quantities. Keep phone numbers and identifiers readable in mixed text. Normalize numeric input without losing leading zeroes.

## Responsibility and overlap

Own language resources and formatting conventions. [SYS-03 Settings](SYS-03-settings.md) persists preferences. [UX-02 Interface](UX-02-interface.md) handles layout. [POS-02 Invoices](POS-02-invoices.md) applies formatting to the invoice document.

Other briefs referencing this feature include [SYS-03 Settings](SYS-03-settings.md).

## Questions for the implementation discussion

For [Phase 1](../plans/phase-1-foundation.md), start every fresh launch in Arabic. Switch between Arabic and English from [Settings](SYS-03-settings.md) during the session. Revisit persistence when employee settings are designed.

How should currency labels, dates, times and codes appear on screen and on paper? Which language does a shared invoice use?

## Example to validate with the owner

Switch language with a partially filled form. Values stay intact and 0123456789 remains Western in both directions.

[All features](README.md) · [Overlapping tasks](OVERLAPS.md) · [Design system](../design/DESIGN_SYSTEM.md)
