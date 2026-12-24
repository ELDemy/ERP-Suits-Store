# [ID] [Feature name]

**Status** — Discussion · [date] · [feature matrix link]

## Outcome and scope

Who performs this task, what problem do they have, and what should they see when finished?

- Included workflows and entry points
- Explicit exclusions and adjacent features to leave alone
- Current behavior, approved changes and sources of decisions

## Overlap and dependencies

Use the [feature index](../features/README.md) to find the current brief. Identify which actions this feature owns, what it reads from others, which shared rules already exist and which changes require a separate task. Ask about unclear ownership before planning.

## Decisions from the owner

| Question | Confirmed answer or unresolved | Effect on scope |
| --- | --- | --- |
| [Ask a specific question] | [Awaiting answer] | [What is blocked] |

## Behavior

| Actor and branch | Starting condition | Action | Result and next valid actions | Denied or error behavior |
| --- | --- | --- | --- | --- |
| [Role] | [State] | [Action] | [State and side effects] | [Recovery] |

List fields, required inputs, validation, defaults, money or date rules, attachments, permissions, audit entries and exceptions. Distinguish scheduled and actual events.

## Platform and offline behavior

- Describe each screen's content-shaped shimmer, reduced-motion fallback and transition to ready, empty and error states. Identify any content that remains usable during refresh.

- Windows layout, keyboard path and resize behavior
- Android layout, touch and back behavior
- Shared controls, Arabic and English labels, digits, density and accessibility
- Local save, restart, sync, retries, conflict resolution and tenant isolation

## Acceptance examples

- AC1 — Given [state], when [action], then [observable outcome].
- AC2 — Given [denied or invalid state], when [action], then [safe result].
- AC3 — Given [offline state], when [reconnect or retry], then [durable outcome].

List remaining questions. Follow [agent rules 2–4](../../AGENTS.md) to decide whether to implement directly or present a plan for approval.
