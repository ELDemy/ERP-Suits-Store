# Agent rules for Five Star ERP

These instructions apply throughout the repository. The project is an offline-first, multi-organization Flutter ERP for Windows, Android and Linux. Five Star is the first customer.

## Non-negotiable working agreement

1. **Never commit anything unless the user explicitly asks for that commit.** Approval to plan, implement, fix, test or finish work does not authorize a commit. Do not stage, amend, push, publish, deploy or change production data without explicit authorization for that action. Protect existing user edits. Never discard or overwrite unrelated work. When asked to create branches, name them `feat/{feature}`, `fix/{fix}`, or `chore/{chore}` using clear human-readable words (no internal slice/ticket jargon or cryptic abbreviations, e.g. `feat/database-and-business-logic`).
2. **Implement small, clear requests directly.** Inspect the current code, relevant brief and overlaps first. For a localized, low-risk change to an existing feature, such as a UI adjustment, a focused fix or fictional demo content, the user's request authorizes implementation. Skip a separate discussion, plan and approval round. Check the result and update affected docs. Ask only about material ambiguities before doing dependent work.
3. **Discuss and plan larger changes first.** For a new feature, substantial redesign, change to business rules, stored data, access, sync or another significant scope expansion, clarify the requirements with the user. Give the owner a concise plan in chat covering scope, affected files, exclusions, risks, tests and Windows-to-Android sequence. Create a separate implementation plan file only when the owner requests one or explicitly agrees to one. For exceptionally large efforts, ask whether the owner wants a detailed written plan before creating it. Wait for explicit approval before implementation, package installation, generation or migrations in that scope. Documentation updates under rule 6 have standing authorization.
4. **Stay within the requested scope.** Make the smallest coherent change. Protect unrelated work. Ask before expanding scope or changing another feature's responsibilities. Do not start the next feature automatically.
5. **Develop Windows first for each feature.** Implement shared logic once and start with the Windows layout. The owner reviews Windows and then Android for the same feature. Preserve state across resizing. Mark a UI feature complete after the owner confirms the agreed checks on both platforms.

6. **Keep project documentation current automatically.** Whenever the user agrees to, adds, changes or withdraws a project decision, feature or rule, update the relevant Markdown files in the same turn without waiting for a separate request. This applies during discussions and while implementation is awaiting approval. Honor explicit instructions to leave files unchanged.
7. **The owner builds and runs the project and emulator.** Agents must never build, compile, launch or run the app, install it on a device, or start, run or interact with an emulator. This applies to direct commands, IDE actions, scripts and delegated tools. Leave runtime verification, including commands that execute project tests, to the owner. Agents can format source, check diffs and use static analysis within approved scope. Report build and runtime checks as awaiting owner verification.

## Recording decisions

- Follow the [documentation workflow](docs/development/WORKFLOW.md). Record agreed agent behavior directly in this file. For a new feature, create a linked discussion brief and matrix entry. Update existing briefs in place.
- Keep proposals and open questions clearly separate from confirmed requirements. If intent is ambiguous, ask before treating anything as agreed. Never turn an agent suggestion or silence into a decision.
- Reconcile superseded guidance and affected links, verify the changes, and tell the user which documents changed. Report any update that could not be saved. Documentation permission never authorizes implementation or Git actions.

## Start here

- Read the existing [feature brief](docs/features/README.md). Apply rules 2 and 3 to the request. Revisit unresolved requirements with the owner and record decisions in the same brief.
- Check [overlapping tasks](docs/features/OVERLAPS.md). Identify the primary feature, rule owners, consumers, prerequisites and shared edits. Confirm the sequence for work requiring a plan. Ask if ownership is unclear. Never duplicate another feature’s logic to bypass a missing dependency.
- Read [current task](docs/planning/CURRENT_TASK.md), [documentation index](docs/INDEX.md) and the feature's [scope](docs/product/FEATURE_MATRIX.md). Inspect the working tree and any applicable local instructions.
- Follow the [workflow](docs/development/WORKFLOW.md). Use the [brief](docs/templates/FEATURE.md), [optional detailed plan](docs/templates/PLAN.md), [coding task](docs/templates/WORK_ITEM.md) and [report](docs/templates/REPORT.md) as appropriate. Keep small changes concise.
- Treat documents as intent. Check code and dependencies for actual implementation. Ask the user about contradictions before changing behavior.

## Code and design rules

- Follow Flutter and Dart best practices and SOLID principles. Prefer focused responsibilities, narrow contracts, constructor injection and composition. Keep business policy out of widgets. Share behavior only where the requirements truly match. Avoid universal CRUD Cubits or generic base classes coupling unrelated features.
- Follow the [architecture](docs/architecture/ARCHITECTURE.md). Use Cubit first. Put each Cubit and its state in a dedicated `cubit/` folder (e.g., `lib/features/<name>/presentation/cubit/`). Emit a sealed `<Name>State` class hierarchy (such as `<Name>LoadingState`, `<Name>LoadedState`, `<Name>ErrorState` extending `<Name>State`) instead of raw lists or primitives. Justify event-based BLoC only for genuine event processing needs. Use get_it for composition. Scope providers to their owner and lifetime. Use MultiBlocProvider only when several Cubits genuinely share a subtree and lifetime. Retain state across frequently visited tabs only when needed.
- Preserve [business rules](docs/product/BUSINESS_RULES.md) and [offline behavior](docs/architecture/OFFLINE_SYNC.md). Use durable local writes, retry-safe synchronization and explicit conflict handling. Enforce organization, employee and branch boundaries. Never put real customer records, credentials or private attachments in code, fixtures, docs or reports.
- Follow the [design system](docs/design/DESIGN_SYSTEM.md) and [component catalog](docs/design/COMPONENT_CATALOG.md). Use configurable branding, centralized theme tokens, bounded ScreenUtil typography, adaptive layouts and three display densities. Preserve accessibility scaling.
- Keep presentation-layer files to 100–150 lines maximum. Extract reusable or non-trivial UI components into separate files under each feature's `presentation/components/` folder, keeping a component inline only if it is very small and used solely in that file. Prefer `StatelessWidget` classes over widget-returning helper functions to avoid unnecessary rebuilds.
- When compact and wide layouts differ substantially, split them into `presentation/compact/` and `presentation/wide/` folders switched by `compactWidth` (`720.0`), not by OS. Keep state/Cubit above the switch so resizing preserves state, and keep shared widgets in `presentation/components/`. Do not create empty `compact/` or `wide/` folders for minor responsive tweaks.
- Define route paths, nested segments, route names, and path parameters as constants in `lib/app/router/app_routes.dart` (`AppRoutes`); never hardcode route strings in navigation calls or `GoRoute` declarations.
- Arabic is primary, English is supported. Localize all user-facing strings. Check RTL and LTR. Display Western digits `0123456789` in both languages.

- Give every screen a shimmer loading state shaped like the content it replaces. Show it during genuine loading waits, keep usable cached content visible during refresh and render ready data immediately. Respect reduced motion with static placeholders. Cover loading, ready, empty and error transitions in the screen review. Follow the [loading guidance](docs/design/DESIGN_SYSTEM.md#motion-and-loading).

## Finish honestly

Review the diff and perform [applicable static checks](docs/development/TESTING.md). Separate actual results from checks awaiting the owner. Update relevant docs and the current handoff within the authorized scope. State what changed, what remains and any decisions still needed. Leave changes uncommitted unless explicitly asked to commit.
