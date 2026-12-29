# Flutter architecture

These are target conventions. Check [pubspec.yaml](../../pubspec.yaml) for actual installations. Create only the structure needed by the approved task.

## Organization

```text
lib/
  app/                 bootstrap, routing, global theme and configuration
  core/                dependency registration, database, sync, platform adapters
  shared/              reusable design system, layouts and common value types
  l10n/                Arabic and English ARB resources
  features/<name>/
    presentation/      screens and shared layout wrappers (~100–150 line flexible guideline; see AGENTS.md)
      cubit/           `<name>_cubit.dart` and sealed `<name>_state.dart` hierarchy (single-value synchronous preference Cubits may emit an immutable typed value/enum directly)
      components/      separate files for shared feature UI components (see AGENTS.md)
      compact/         only when compact layout (`< compactWidth`) differs substantially
      wide/            only when wide layout (`>= compactWidth`) differs substantially
    domain/            business types, policies and repository contracts as needed
    data/              repository implementations, mapping and data sources
test/                  mirrors the behavior under test
integration_test/      complete workflows
supabase/migrations/   versioned server changes once approved
```

An interaction travels from the widget to a Cubit method, then a domain operation or repository. Repository streams return observable data to the Cubit. Widgets render immutable state and handle UI effects. Put cross-record transactions and policy in focused services or use cases where complexity warrants them. Keep Flutter types out of business rules.

## Cubit and dependency lifetimes

- Use `flutter_bloc` with Cubit by default. Prefer operations like `confirmDelivery()`. Use event-based BLoC only when event sequencing, cancellation or concurrency materially requires it. Document the reason and test the event behavior.
- Use `get_it` for composition and constructor injection for dependencies. Register screen Cubits as factories. Scope session, tenant data and shared services deliberately. Dispose subscriptions, controllers and stale tenant resources.
- Provide the smallest practical lifetime. For one screen use one `BlocProvider` where sufficient. Open a picker with a local Cubit. Return the selection to the owning form.
- Frequent navigation can justify retaining a Cubit above related tabs to preserve a draft, filters or selection. First identify which state must survive and when it must be reset. Avoid rebuilding providers on every resize.
- Use `MultiBlocProvider` only when multiple independent Cubits genuinely share a subtree and lifetime. Record why they belong together. Do not preload all home services for convenience. Use `BlocProvider.value` only for an existing instance whose owner manages disposal.
- Use selectors for focused updates, builders for rendering and listeners for one-time effects. Guard double submission and stale results. Keep draft changes independent of loading and synchronization indicators.

## Reuse without coupling

Apply SOLID in proportion to the problem. Each class should own one reason to change. Offer small interfaces, interchangeable implementations and explicit dependencies. Prefer composition over inheritance. Add an abstraction when it solves an observed problem.

| Share when behavior matches | Keep with the feature |
| --- | --- |
| Table layout, pagination controls, selection UI, search field, empty and retry views | Query, permissions, filters, loading strategy, deletion rules and business state |
| Split view, date input, money display and dialogs | Booking transitions, cash corrections, stock availability and settlement |
| Focus handling, input accessibility and layout | Which fields are required and which workflow owns a draft |

Avoid a universal CRUD Cubit, entity base class or form engine. A customers list and a suppliers list may compose the same table with unrelated Cubits. A payment correction cannot inherit generic delete behavior. Avoid importing another feature's presentation internals. Introduce a narrow contract only when an agreed workflow needs it.

## Working stack

- Navigation uses `go_router`. Keep route identity independent of widget instances. Windows and Android share paths, actions, Cubits and repositories.
- Use Freezed and `json_serializable` where immutable models and mapping justify generation. Use `build_runner` for generated files. Avoid redundant equality machinery.
- Use Drift and SQLite locally, Supabase Auth, PostgreSQL and Storage remotely. Use stable IDs suitable for offline creation. See [offline design](OFFLINE_SYNC.md).
- Use Flutter gen-l10n, ARB, `intl`, ScreenUtil with bounds, and theme extensions. Keep the brand configuration separate from shared controls.
- Evaluate advanced grid packages against Arabic keyboard interaction, performance and licensing before selection. Start with native controls when sufficient. Evaluate Android push delivery, PDF, printing and sharing per target. Avoid bulk dependency installation.

## Organization boundaries

Resolve organization, employee and active branch before accessing business data. Scope caches, files, pending operations, keys and report queries. Enforce remote access in PostgreSQL row policies, storage policies and trusted operations. Client-side visibility supports usability. It cannot grant authority. Keep privileged credentials outside Flutter.

For schema changes, plan local and server upgrades together, compatibility with older offline clients, staging fixtures, rollback or recovery, and tests for unauthorized reads and writes. Document the chosen tenant storage model and identifiers before implementing migrations.
