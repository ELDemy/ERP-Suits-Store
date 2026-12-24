# [ID] [Feature] implementation plan

Use this template only when the owner requests or approves a detailed plan file. Present ordinary plans in chat. See the [workflow](../development/WORKFLOW.md).

- **State** — Awaiting owner approval
- **Brief** — [link]
- **Approval evidence** — [date and actual owner instruction, once received]

## Scope

- Outcome and acceptance IDs
- Explicit exclusions
- Clarifications resolved and remaining blockers
- Current implementation, constraints and relevant owner decisions

## Overlapping tasks

Primary feature ID and user outcome — [ID and outcome]. Check [overlapping tasks](../features/OVERLAPS.md) and existing plans. If there is no overlap, say why.

| Action or shared file | Owner of the rule or write | Consumers | Existing work or prerequisite | Allowed edit and order | Integration check |
| --- | --- | --- | --- | --- | --- |
| [Action] | [Feature ID] | [Read-only IDs] | [Task or contract] | [Scope or leave untouched] | [Expected effect exactly once] |

List any unresolved ownership or scope questions before requesting approval.

## Proposed changes

| File or area | Reason | Scope and consumers | Risk and recovery |
| --- | --- | --- | --- |
| [Path] | [Requirement] | [Affected behavior] | [Mitigation] |

Explain any cross-feature edits, dependencies, generated output, data migration and rollback. Identify existing components to reuse. Describe Cubit ownership, lifetime and reset. Justify BLoC events or MultiBlocProvider if needed.

## Sequence

1. [Contracts, rules, tests, local persistence, synchronization and access checks as applicable]
2. [Cubit and immutable state]
3. [Windows implementation and owner build and run checkpoint]
4. [Android adaptation and owner device or emulator check]
5. [Agent static checks, owner runtime checks, documents and report]

## Verification

| Acceptance ID | Test or command | Platform, locale, density and connectivity | Expected result |
| --- | --- | --- | --- |
| AC1 | [Test] | [Case] | [Observable result] |

## Approval request

Summarize what will change and ask the owner to approve the plan or correct it. Do not start implementation without an answer. Approval covers only this scope and gives no Git commit permission.
