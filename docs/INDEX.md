# Five Star project guide

Start at [AGENTS.md](../AGENTS.md) for contributor rules and [current task](planning/CURRENT_TASK.md) for the handoff. Read the documents relevant to the requested change.

## Where decisions live

| Question | Source of truth |
| --- | --- |
| Who uses the product and why? | [Product requirements and roles](product/PRD.md) |
| What is included, suggested or undecided? | [Feature matrix](product/FEATURE_MATRIX.md) |
| What does each feature do and what should we revisit? | [Feature briefs](features/README.md) |
| Which task owns a shared action or change? | [Overlapping tasks](features/OVERLAPS.md) |
| How does the store work today? | [Booking workflow and AppSheet field map](product/BOOKING_WORKFLOW.md) |
| Which rules must every screen preserve? | [Business rules and unresolved policies](product/BUSINESS_RULES.md) |
| How do features, Cubits and dependencies fit together? | [Architecture](architecture/ARCHITECTURE.md) |
| What is the proposed database schema? | [Core database schema (review draft)](architecture/DATABASE_SCHEMA.md) and [column-by-column table reference](architecture/DATABASE_TABLES_REFERENCE.md) |
| What happens without internet? | [Offline operation and synchronization](architecture/OFFLINE_SYNC.md) |
| How should photos, IDs, invoices and Storage work? | [Attachments, photos and file storage guide](architecture/ATTACHMENTS_AND_STORAGE.md) |
| What should screens look like? | [Design system and display density](design/DESIGN_SYSTEM.md) |
| Which controls and layouts should we reuse? | [Component catalog](design/COMPONENT_CATALOG.md) |
| How do I run the project? | [Local setup](development/SETUP.md) |
| When can I edit code? | [Discussion, planning and delivery](development/WORKFLOW.md) |
| What counts as complete? | [Testing and acceptance](development/TESTING.md) |
| What comes next? | [Roadmap](planning/ROADMAP.md) and [progress](planning/PROGRESS.md) |

## Working documents

Use the same feature ID from the matrix throughout a change. The examples below illustrate naming only. Record decisions and new features automatically under the [documentation workflow](development/WORKFLOW.md). Present plans for new features and substantial changes in chat for approval. Implement small, clear requests directly.

| Step | Copy from | Destination example |
| --- | --- | --- |
| Expand the existing brief after discussion | [Feature template](templates/FEATURE.md) | [BKG-01 booking entry](features/BKG-01-booking-entry.md) |
| Agree on implementation | Chat message | A [detailed plan](templates/PLAN.md) file only by owner request or agreement |
| Implement a bounded change | [Coding task](templates/WORK_ITEM.md) | An agreed step in chat or an existing handoff |
| Record a lasting choice | [Decision](templates/DECISION.md) | `docs/decisions/001-booking-stages.md` |
| Reproduce a defect | [Bug](templates/BUG.md) | A work item or issue |
| Report results or a handoff | [Report](templates/REPORT.md) | `docs/reports/BKG-01-booking.md` |

Use English for engineering documents. Keep exact Arabic UI examples where they clarify meaning. Never paste real customer data, access keys or production exports into examples. Update the authoritative document when a decision changes and link to it from plans. Avoid duplicate lists of changing requirements.
