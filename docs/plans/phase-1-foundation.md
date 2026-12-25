# Phase 1 · App foundation and Home shell

**Implementation approved.** The owner asked to commit the current changes and proceed with Phase 1. The first Flutter review uses the approved fictional workflows, category and size filters and a compact navigation bar with the same three working destinations as the Windows sidebar.

## Confirmed for the first review

- Start with a Windows shell populated with fictional products and appointments for the client proposal. Show the sidebar, top bar and Home screen. Home is the searchable, filterable product grid. المواعيد has its own sidebar entry. Use كاشير for POS. Group related screens under their parent destination using a horizontal top tab bar. Adapt the agreed layout to Android after Windows review.
- Keep the existing identifiers during development. Decide the commercial product name and installed identity before distribution. The Dart package, Windows executable name and launcher label currently use `suits_store`. Android uses `com.dmy.fivestar.suits_store` and Windows company metadata includes `com.dmy.fivestar`. Keep the client's logo, colors and name configurable separately.
- Every fresh launch starts in Arabic, regardless of the system language. Allow English within the running session. Navigation and resizing must preserve the in-memory choice. No saved language or employee preferences in this phase.

## Proposed navigation for discussion

Home, Appointments, the Arabic Cashier label and the grouping pattern are confirmed. Other labels, order and child tabs remain proposals.

| Sidebar entry in Arabic | English | Content as features become available |
| --- | --- | --- |
| الرئيسية | Home | Search, filters and product grid |
| المواعيد | Appointments | Five daily groups with a calendar opened from the date |
| كاشير | Cashier | Product selection, checkout and invoice lookup |
| العملاء | Customers | Profiles, statements and history |
| المخزون | Inventory | Products, sale quantities and physical rental pieces |
| التجهيز | Preparation | Checklists, laundry and workshop |
| المشتريات | Purchasing | Purchases, receiving and suppliers |
| الحسابات | Finance | Cashbox, expenses, balances and corrections |
| الإدارة | Administration | Staff, permissions, branches and payroll |
| التقارير | Reports | Management dashboard and detailed reports |
| الإعدادات | Settings | Personal and organization settings, pinned near the bottom |

The global top bar stays above page content. A separate horizontal tab bar within a grouped destination switches related screens, for example المخزون → المنتجات، قطع الإيجار، حركة المخزون، التصنيفات. Single screens do not need a tab bar. Keep route identity and icons common across layouts. Preview Home, Appointments and the Cashier picker using fictional data. تقويم الحجوزات belongs inside Appointments.

The [preview review](phase-1-interface-review.md) moves the session language switch into Settings. Keep the branch, sidebar toggle and fictional-data flag in the shell. Sync, alerts and profile remain future proposals.

Home supports browsing, search and filters. Open a dedicated product details screen from each card. For the first review, use fictional products. See the [Home brief](../features/HOME-01-product-grid.md). Cashier opens its own searchable product selection screen and owns the cart.

Appointments has a single daily list. The date above it opens a booking calendar dialog. The daily list uses Option A with five stacked groups. Laundry and Tailoring each have إرسال and استلام subsections. Include all their scheduled work. Show milestones such as the tailoring completion deadline alongside receipt where relevant. The demo uses fictional records.

## Proposed first files

```text
lib/
  main.dart                                entry point only
  app/
    bootstrap.dart                         initialize and compose dependencies
    app.dart                               locale binding and MaterialApp.router
    config/app_config.dart                 startup options and initial brand selection
    router/app_router.dart                 Home route and fallback
    navigation/app_destinations.dart       IDs, label keys and icons
    shell/
      app_shell.dart                       select layout by constraints
      desktop_shell.dart                   Windows chrome
      app_sidebar.dart
      app_top_bar.dart
      section_tabs.dart                    related screens within a destination
      mobile_shell.dart                    after Windows review
    locale/locale_cubit.dart               session-only language
  core/di/injection.dart                   explicit get_it registrations
  l10n/
    app_ar.arb
    app_en.arb
    formatters.dart                        display helpers for date and Western digits
  shared/design_system/
    app_theme.dart                         shared light theme
    app_typography.dart                    bounded ScreenUtil styles
  features/home/presentation/
    home_screen.dart                       fictional preview content
test/
  app/                                     startup, locale, routes and shell tests
  l10n/                                    format and digit tests
  features/home/                           Home layout tests
```

Create only files that serve the agreed scope. App-specific composition belongs in `app/`, technical infrastructure in `core/` and reusable UI in `shared/`. Add `data/`, `domain/` and `presentation/` inside real features as needed. No empty modules or generic CRUD base classes. See [architecture](../architecture/ARCHITECTURE.md).

## Setup and boundaries

1. Check the original [entry point](../../lib/main.dart), [counter test](../../test/widget_test.dart) and package constraints. Retain the existing Material UI setup. Configure `pubspec.yaml` and `l10n.yaml`. After approval, resolve dependencies and check `pubspec.lock` and generated changes.
2. Use `flutter_bloc`, `get_it`, `go_router`, `flutter_screenutil`, Flutter SDK `flutter_localizations` and `intl`. Use `flutter_test` for initial coverage. Verify compatibility at implementation. Check font assets and icon choice before bundling anything. Defer generators for domain models, preference storage, Drift, Supabase and notification integrations.
3. Keep a single entry point. Initialize Flutter and dependencies once. Provide one app-scoped LocaleCubit through BlocProvider with constructor injection. Keep sidebar collapse local. Derive selected destination from the router. Avoid a global navigation Cubit and MultiBlocProvider.
4. Keep the router stable across locale changes. Propose `/` as Home. Show a localized way back for unknown routes. Keep startup independent of internet and organization credentials.
5. Use the [design rules](../design/DESIGN_SYSTEM.md) for the initial theme. Use constraints to adapt navigation, keep typography bounds central and apply accessibility scaling once. Defer the component gallery, density controls and full theme tuning to Phase 2.

## Overlapping work

| Owner | In this phase | Excluded |
| --- | --- | --- |
| [UX-02 Interface](../features/UX-02-interface.md) | Primary owner of shell, navigation and minimum theme | Full component library and density preferences |
| [UX-01 Languages](../features/UX-01-languages.md) | Arabic startup, English toggle, Western digits, direction | Invoice and business formatting policies |
| [HOME-01 Product grid](../features/HOME-01-product-grid.md) | Home search, filter and grid layout | Real catalog, inventory writes, reservations and cart operations |
| [DAY-01 Appointments](../features/DAY-01-today.md) | Dedicated sidebar entry, fictional daily schedule and booking calendar preview | Appointment queries, actions, real counts and stage changes |
| [SYS-03 Settings](../features/SYS-03-settings.md) | [Review change](phase-1-interface-review.md) moves session language selection into Settings | Future employee or device preferences |
| [SYS-01 Organizations](../features/SYS-01-organizations.md) | Configurable client identity boundary | Organization provisioning, tenancy and branch selection |
| [REP-01 Dashboard](../features/REP-01-dashboard.md) | Discuss future placement only | Metrics and management queries |

## Sequence and verification after approval

1. Capture baseline checks. Set up app composition, routing, localization, theme and unit tests. Replace the counter test when replacing the demo. Check for unrelated native changes.
2. Implement for Windows first. The owner builds and reviews the running sidebar, top bar, product grid and related fictional workflows, including collapse, resizing, keyboard focus and large text.
3. Adapt Android using the same routes, localization, theme and Home. The owner builds and checks touch targets, narrow windows, back behavior and text scaling on their device or emulator.
4. Format changed sources and run static analysis. Record the owner's runtime results and remaining checks in the [report](../reports/phase-1-foundation.md).

| ID | Expected behavior |
| --- | --- |
| AC1 | Cold startup works offline and shows Arabic RTL even on an English system. |
| AC2 | Changing to English moves navigation to the left and translates labels. The route and current language survive resize. Western digits and leading zeroes remain intact. |
| AC3 | Restarting after selecting English returns to Arabic. |
| AC4 | The fictional product grid, product details, grouped appointments and Cashier picker are usable with large text and narrow windows. |
| AC5 | The approved Android navigation reaches the same Home. Unknown routes recover safely. |

## Choices for the first review

- Use one fictional variant per product card. Review production grid granularity, additional filters and product fields with Inventory.
- Show a separately labeled tailoring completion deadline in the receipt subsection for the demo.
- The sidebar and compact layouts now share Home, Appointments, Cashier and More. Settings is accessed through [More](phase-1-navigation-readability.md). Future inactive management labels remain in the preview sidebar.
