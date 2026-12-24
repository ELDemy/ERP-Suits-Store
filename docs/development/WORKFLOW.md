# Working on a feature

## 1. Check the scope

Read the [current task](../planning/CURRENT_TASK.md), [feature matrix](../product/FEATURE_MATRIX.md), applicable rules and existing code. For a clear, small change within an existing feature, check ownership and proceed directly to section 3. Revisit new features and substantial changes with the owner before implementation.

Summarize what is known. Ask short, specific questions about unclear behavior, actors, inputs, validations, exceptions, scope and expected results. Do not assume an unanswered question has a default answer. Reuse decisions already given.

### Record decisions during discussion

The owner has authorized ongoing Markdown maintenance. Before replying, save new decisions even if the conversation ends before a plan is approved. Respect any explicit request for chat-only discussion or no edits. Capture the outcome in the [authoritative document](../INDEX.md) without copying the conversation.

| What changed | Where to record it |
| --- | --- |
| Agent behavior or development rule | Update [AGENTS.md](../../AGENTS.md) and any affected workflow, checklist or template. |
| New feature requested by the owner | Check for overlap first. For distinct scope, assign an unused stable ID, add a [matrix entry](../product/FEATURE_MATRIX.md), create a [discussion brief](../templates/FEATURE.md) and link it in the [feature index](../features/README.md). Do not renumber earlier IDs. |
| Existing feature or business rule | Update the owning brief, remove answered questions and revise affected matrix scope, [shared rules](../product/BUSINESS_RULES.md) and [overlap boundaries](../features/OVERLAPS.md). |
| Design, architecture or offline decision | Update the corresponding design or architecture document. Use a [decision record](../templates/DECISION.md) for a lasting tradeoff that affects later features. |
| Priority, plan approval or delivery change | Update the relevant plan, roadmap, progress or handoff only where the actual status changed. |

If a new rule or feature is still under discussion, record any durable unresolved question as **Proposed** or **Open** in the relevant brief or planning document. Keep it out of binding rules and planned scope until confirmed. Ask if the user’s intent is unclear. For example, agreeing to add a feature records a requirement. Get explicit approval for the proposed scope in chat before coding a substantial change.

When a decision changes, replace conflicting guidance and mark older decision records superseded where applicable. Check links, references and affected feature IDs. Mention the updated files and any remaining uncertainties in the reply.

## 2. Plan new features and substantial changes

Open the [existing brief](../features/README.md) and review [overlapping tasks](../features/OVERLAPS.md). Confirm the boundaries with the owner. Reuse the brief rather than creating a duplicate. Split work by responsibility when several features are involved. Identify prerequisites and the order of changes to shared code. A reference to another feature is not permission to implement it.

Present a concise plan in the conversation. Include scope, exclusions, affected files, dependencies, cross-feature effects, data changes, risks, tests and the Windows-to-Android sequence. Wait for explicit approval before implementation. For exceptionally large efforts, ask whether a [detailed implementation document](../templates/PLAN.md) would help. Create it only when requested or explicitly approved. Keep durable decisions in the existing briefs and handoff under section 1.

Small, clear UI adjustments, focused fixes and fictional demo content can proceed directly under [agent rules 2–4](../../AGENTS.md). For larger changes, reuse an existing approval within its scope.

## 3. Implement the smallest agreed change

Use [coding tasks](../templates/WORK_ITEM.md) to split the plan when helpful. Check working tree changes before editing. Protect unrelated user work. Avoid incidental formatting, broad refactors or dependency upgrades. When an unexpected shared change or business choice is required, explain why and obtain clarification before expanding the plan.

Implement the necessary contracts, rules, persistence and Cubit first. Implement the Windows layout before adapting Android and share the business logic. The owner builds, runs and reviews both targets, starting with Windows. Follow the agreed review checkpoint and identify any platform checks that apply to work without UI.

## 4. Verify and report

Follow [testing and acceptance](TESTING.md). Compare the final diff with the approved scope, record static evidence and list runtime checks for the owner in the [report](../templates/REPORT.md). Update relevant specifications and tracking documents. Wait for the owner's direction before starting another feature.

For a defect use the [bug template](../templates/BUG.md). Record durable design decisions using the [decision template](../templates/DECISION.md) when they affect later features. Reference the decision from the relevant rule.

## 5. Version control

Leave work uncommitted unless the owner explicitly asks for a commit. Approval to implement is separate from permission to commit. If asked to commit, inspect the diff and stage only the requested changes. Publishing, pushing and deployment each require their own authorization.
