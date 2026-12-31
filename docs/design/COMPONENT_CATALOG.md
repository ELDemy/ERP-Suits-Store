# Component catalog

All entries are planned candidates. Check the source before creating a widget. A theme setting or existing Flutter control may already solve the need. Add implementation paths, usage examples and verified states here when controls are built.

| Family | Candidates | Review in the playground |
| --- | --- | --- |
| Shell | AppShell, AppPage, AppSidebar, AppNavigationBar, AppPageHeader | Active branch, permissions, collapse, focus, RTL |
| Content | AppSection, AppSplitView, AppMasterDetail, AppFormLayout | Selection, resize, empty detail, draft retention |
| Actions | AppButton, AppIconButton, AppSplitButton | Primary, secondary, destructive, loading, disabled, keyboard |
| Fields | Text, phone, money, quantity, measurement, search | Validation, error, required, read-only, paste, Western digits |
| Selection | Dropdown, searchable picker, multiselect, date, time, date range | Keyboard, no results, optional time, long Arabic labels |
| Tables | AppDataTable, toolbar, pagination, filters, selection actions | Sorting, keyboard, density, loading more, empty and retry |
| Display | Cards, badges, info tiles, amount and date formatting | Long labels, status icon and text, mixed-direction references |
| Feedback | Snackbar, screen-specific shimmer, empty, error and retry | Reduced motion, cached content, failure, accessible announcements |
| Overlays | Confirmation dialog, side panel, bottom sheet | Dismissal, return focus, unsaved changes |
| Attachments | Image capture, file picker, preview | Missing file, offline copy, upload progress, retry |
| Connectivity | Offline banner, sync indicator and details | Last sync, unsent operations, photos, failures and conflicts |

## Shared preview controls

[PageContent](../../lib/shared/design_system/page_content.dart) hosts the compact brand header, optional Back button and [loading placeholders](../../lib/shared/design_system/loading_skeleton.dart). Choose the catalog, schedule, details, preferences or list layout and set loading only during a real initial wait. [ContentFade](../../lib/shared/design_system/content_motion.dart) accepts a revision for changing results while retaining one live widget subtree. Check reduced motion with static content.

## Implemented Phase 2 controls

| Component | Path | Notes |
| --- | --- | --- |
| `BrandConfig` | [brand_config.dart](../../lib/shared/design_system/brand_config.dart) | Five Star default + playground-only `sampleAlternate` |
| `AppSemanticColors`, `AppDensityTokens` | [theme_extensions.dart](../../lib/shared/design_system/theme_extensions.dart) | `ThemeExtension`s consumed via `context.semanticColors` / `context.densityTokens` |
| `DisplayDensity`, store & Cubit | [display_density.dart](../../lib/shared/design_system/density/display_density.dart), [display_density_store.dart](../../lib/shared/design_system/density/display_density_store.dart), [display_density_cubit.dart](../../lib/shared/design_system/density/cubit/display_density_cubit.dart) | Compact `44` / Comfortable `56` / Spacious `68` logical px; persisted per device via `shared_preferences` |
| `AppButton` | [app_button.dart](../../lib/shared/design_system/components/app_button.dart) | Primary, secondary, destructive, loading, disabled, gold focus ring |
| `AppIconButton` | [app_icon_button.dart](../../lib/shared/design_system/components/app_icon_button.dart) | Tooltip, selected/destructive states, visible focus ring |
| `AppTextField` | [app_text_field.dart](../../lib/shared/design_system/components/app_text_field.dart) | Density-aware `TextFormField` with required indicator |
| `AppPhoneField` | [app_phone_field.dart](../../lib/shared/design_system/components/app_phone_field.dart) | LTR, Arabic→Western digit normalization, preserves leading zeroes |
| `AppMoneyField` | [app_money_field.dart](../../lib/shared/design_system/components/app_money_field.dart) | Integer piasters parser/formatter (`parseMoneyToPiasters`), no floats |
| `AppQuantityField` | [app_quantity_field.dart](../../lib/shared/design_system/components/app_quantity_field.dart) | Stepper + manual Arabic/Western digit entry clamped to `[min, max]` |
| `AppStatusBadge` | [app_status_badge.dart](../../lib/shared/design_system/components/app_status_badge.dart) | Always pairs icon + label text across 6 semantic tones |
| `AppStateView` | [app_state_view.dart](../../lib/shared/design_system/components/app_state_view.dart) | Empty & error/retry views |
| `AppConfirmDialog` | [app_confirm_dialog.dart](../../lib/shared/design_system/components/app_confirm_dialog.dart) | Safe/destructive variants, Escape dismisses with `false` |
| `showAppOverlaySheet` | [app_overlay_sheet.dart](../../lib/shared/design_system/components/app_overlay_sheet.dart) | Side panel at `≥ 720.0`, bottom sheet below `720.0`, Escape dismissal |
| Component playground | [playground_screen.dart](../../lib/features/playground/presentation/playground_screen.dart) | `kDebugMode`-guarded route at `AppRoutes.playground` (`/more/playground`) |

## Boundaries

A product picker composes a shared search control but owns availability and item selection in inventory. A payment summary can reuse a money formatter while settlements stay in payments. A table exposes callbacks for sort, page and selection. The consuming Cubit owns the query. Do not put business repositories in shared visual controls.

## Phase 2 scope (confirmed December 2026)

Lean Phase 2 before Phase 3 covers:
- Typed `BrandConfig` feeding `AppTheme` (Five Star default + sample second brand toggle in playground only).
- Display density (Compact 44 / Comfortable 56 / Spacious 68 logical px) persisted locally per device via `shared_preferences`.
- Core shared controls: `AppButton`, `AppIconButton`, `AppTextField`, `AppPhoneField` (preserves leading zeroes), `AppMoneyField` (emits integer piasters), `AppQuantityField`, `AppConfirmDialog`, `AppBottomSheet` / `AppSidePanel`, status badges, and empty / error / retry views.
- Baseline keyboard behavior (Tab/Shift+Tab, gold focus ring, Escape on overlays, Enter on safe forms).
- Dev-only `/playground` route guarded by `kDebugMode` with a link inside Settings (hidden in release builds).

Deferred until their owning phases: `AppDataTable`, attachment capture/preview, offline banner/sync indicator, global desktop hotkeys, and a desktop-friendly notification toast replacing plain bottom `SnackBar`s on wide/Windows layouts (exact placement — e.g., top-center or top-end corner — pause-on-hover, dismiss button, stacking limit, reduced-motion fade, and RTL/LTR alignment to be confirmed before implementation).

## Playground acceptance

Use synthetic data. Compare all three densities, both directions, normal and large text, keyboard-only and touch, narrow and wide windows. Show an appointments list with a selected booking and a long Arabic customer name as the reference composition. Check focus retention, overflow, disabled actions and visual consistency. Keep playground routes out of production.
