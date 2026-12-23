# Agent rules for Five Star ERP

These instructions apply throughout the repository. The project is an offline-first, multi-organization Flutter ERP for Windows and Android. Five Star is the first customer.

## Non-negotiable working agreement

1. **Never commit anything unless the user explicitly asks for that commit.** Approval to plan, implement, fix, test or finish work does not authorize a commit. Do not stage, amend, push, publish, deploy or change production data without explicit authorization for that action. Protect existing user edits. Never discard or overwrite unrelated work.
2. **Discuss every feature again with the user before implementation.** Read the relevant docs and inspect the current code first. Clarify the exact outcome, scope, business rules, edge cases, UI, data, permissions, offline behavior and acceptance examples. Do not guess missing requirements. Ask targeted questions and wait for answers before proceeding with dependent work.
3. **Plan first and wait for explicit approval.** Present the intended changes, affected files, exclusions, risks, tests and Windows-to-Android sequence before coding. A backlog item, template, old discussion or silence is not approval. Do not install packages, generate files, edit implementation or run migrations before the plan is approved. Documentation updates under rule 6 have standing authorization.
4. **Stay within the approved feature.** Make the smallest coherent change. Avoid unrelated features, formatting, dependency upgrades and refactors. Explain any necessary cross-feature change and get approval if it falls outside the plan. Pause and ask if new information changes scope. Do not start the next feature automatically.
5. **Develop Windows first for each feature.** Implement shared logic once, finish and review the Windows layout, then adapt and test Android for that same feature. Preserve state across resizing. Do not declare a UI feature complete until both platforms pass its agreed checks.

6. **Keep project documentation current automatically.** Whenever the user agrees to, adds, changes or withdraws a project decision, feature or rule, update the relevant Markdown files in the same turn without waiting for a separate request. This applies during discussions and while implementation is awaiting approval. Honor explicit instructions to leave files unchanged.

## Recording decisions

- Follow the [documentation workflow](docs/development/WORKFLOW.md). Record agreed agent behavior directly in this file. For a new feature, create a linked discussion brief and matrix entry. Update existing briefs in place.
- Keep proposals and open questions clearly separate from confirmed requirements. If intent is ambiguous, ask before treating anything as agreed. Never turn an agent suggestion or silence into a decision.
- Reconcile superseded guidance and affected links, verify the changes, and tell the user which documents changed. Report any update that could not be saved. Documentation permission never authorizes implementation or Git actions.

## Start here

- Open the existing [feature brief](docs/features/README.md) before discussing the feature. Its examples and proposed boundaries are prompts for review, never approval. Revisit the details with the user and record decisions in the same brief.
- Check [overlapping tasks](docs/features/OVERLAPS.md). Identify a primary feature, owners of each rule or write, read-only consumers, prerequisites and any shared files already being changed. Agree on the scope and order before editing. Ask if ownership is unclear. Never duplicate another feature’s logic to bypass a missing dependency.
- Read [current task](docs/planning/CURRENT_TASK.md), [documentation index](docs/INDEX.md) and the feature's [scope](docs/product/FEATURE_MATRIX.md). Inspect the working tree and any applicable local instructions.
- Follow the [workflow](docs/development/WORKFLOW.md). Use the [brief](docs/templates/FEATURE.md), [plan](docs/templates/PLAN.md), [coding task](docs/templates/WORK_ITEM.md) and [report](docs/templates/REPORT.md) as appropriate. Keep small changes concise.
- Treat documents as intent. Check code and dependencies for actual implementation. Ask the user about contradictions before changing behavior.

## Code and design rules

- Follow Flutter and Dart best practices and SOLID principles. Prefer focused responsibilities, narrow contracts, constructor injection and composition. Keep business policy out of widgets. Share behavior only where the requirements truly match. Avoid universal CRUD Cubits or generic base classes coupling unrelated features.
- Follow the [architecture](docs/architecture/ARCHITECTURE.md). Use Cubit first. Justify event-based BLoC only for genuine event processing needs. Use get_it for composition. Scope providers to their owner and lifetime. Use MultiBlocProvider only when several Cubits genuinely share a subtree and lifetime. Retain state across frequently visited tabs only when needed.
- Preserve [business rules](docs/product/BUSINESS_RULES.md) and [offline behavior](docs/architecture/OFFLINE_SYNC.md). Use durable local writes, retry-safe synchronization and explicit conflict handling. Enforce organization, employee and branch boundaries. Never put real customer records, credentials or private attachments in code, fixtures, docs or reports.
- Follow the [design system](docs/design/DESIGN_SYSTEM.md) and [component catalog](docs/design/COMPONENT_CATALOG.md). Use configurable branding, centralized theme tokens, bounded ScreenUtil typography, adaptive layouts and three display densities. Preserve accessibility scaling.
- Arabic is primary, English is supported. Localize all user-facing strings. Check RTL and LTR. Display Western digits `0123456789` in both languages.

## Finish honestly

Review the diff. Run [applicable checks](docs/development/TESTING.md), report actual results and distinguish blocked or unrun tests. Update relevant docs and the current handoff within the authorized scope. State what changed, what remains and any decisions still needed. Leave changes uncommitted unless explicitly asked to commit.
