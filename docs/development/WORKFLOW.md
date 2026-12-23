# Working on a feature

## 1. Discuss before building

Read the [current task](../planning/CURRENT_TASK.md), [feature matrix](../product/FEATURE_MATRIX.md), applicable rules and existing code. Read-only inspection can answer repository questions. Revisit the requested feature with the owner every time before beginning implementation, even if its name appears on the roadmap.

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

If a new rule or feature is still under discussion, record any durable unresolved question as **Proposed** or **Open** in the relevant brief or planning document. Keep it out of binding rules and planned scope until confirmed. Ask if the user’s intent is unclear. For example, agreeing to add a feature records a requirement. It still needs a fresh discussion and an approved implementation plan before coding.

When a decision changes, replace conflicting guidance and mark older decision records superseded where applicable. Check links, references and affected feature IDs. Mention the updated files and any remaining uncertainties in the reply.

## 2. Plan and wait

Open the [existing brief](../features/README.md) and review [overlapping tasks](../features/OVERLAPS.md). Confirm the boundaries with the owner. Reuse the brief rather than creating a duplicate. Split work by responsibility when several features are involved. Identify prerequisites and the order of changes to shared code. A reference to another feature is not permission to implement it.

Use the [feature brief](../templates/FEATURE.md) and [plan](../templates/PLAN.md) in chat or approved documentation. Present the scope, exclusions, touched files, dependencies, cross-feature effects, data changes, tests and order of work. Agree examples that can be verified. Wait for explicit approval of the plan before implementation. A recommendation, old approval for another feature or time without a reply cannot authorize work.

A small fix can use a short chat plan with the same boundaries. If the user already approved a specific plan, execute within that scope without requesting the same permission again.

## 3. Implement the smallest agreed change

Use [coding tasks](../templates/WORK_ITEM.md) to split the plan when helpful. Check working tree changes before editing. Protect unrelated user work. Avoid incidental formatting, broad refactors or dependency upgrades. When an unexpected shared change or business choice is required, explain why and obtain clarification before expanding the plan.

Implement the necessary contracts, rules, persistence and Cubit first. Build and review Windows, then build Android for that feature. Share state and business logic. If a Windows review requires owner feedback, stop at that agreed checkpoint. For work with no UI, explain which platform checks still apply.

## 4. Verify and report

Follow [testing and acceptance](TESTING.md). Compare the final diff with the approved scope. Record the outcome using the [report](../templates/REPORT.md). Update only relevant specifications and tracking documents. A blocked verification remains visible. Do not start another feature automatically.

For a defect use the [bug template](../templates/BUG.md). Record durable design decisions using the [decision template](../templates/DECISION.md) when they affect later features. Reference the decision from the relevant rule.

## 5. Version control

Leave work uncommitted unless the owner explicitly asks for a commit. Approval to implement is separate from permission to commit. If asked to commit, inspect the diff and stage only the requested changes. Publishing, pushing and deployment each require their own authorization.
