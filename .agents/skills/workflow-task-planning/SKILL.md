---
name: workflow-task-planning
description: >-
  Executes the Task Planning governance workflow (Issues -> Dependency Analysis -> Task Breakdown ->
  Prioritization -> GitHub Publishing), including 8-field refactoring proposals. Invoke with
  /workflow-task-planning.
---

# Workflow: Task Planning

## Purpose
Break requirements, open issues, or technical debt items into small, dependency-ordered, prioritized, independently reviewable tasks published to GitHub for human implementation.

## Invocation
- Slash command: `/workflow-task-planning`
- Natural language: "Break down issue #N / plan tasks for `TD-005` / prioritize next sprint tasks."

## Activation & Negative Conditions
- **Use when:** Decomposing work into actionable tasks, planning refactoring proposals (8-field brief), or ordering cross-service dependencies.
- **Do not use when:** Asked to execute implementation or refactoring directly (AI is governance-only).

## Lifecycle Alignment
Operates across **`PROPOSED → DISCUSSION → ACCEPTED`** *(planning & publishing)*. Full lifecycle: `PROPOSED → DISCUSSION → ACCEPTED → IMPLEMENTED → VERIFIED` (**only humans implement application changes**).

## Specialist Routing
- Primary: **Planner** (`docs/ai/agents/planner.md`)
- Conditional: **Architecture Reviewer** (contracts/shared libs), **Quality Reviewer** (prerequisite characterization tests, `TD-001`), **Technical Debt Manager** (`TD-NNN` alignment)
- Publishing: **GitHub Coordinator** (`docs/ai/agents/github-coordinator.md`)

## Step-by-Step Procedure
1. **Issues intake:** Fetch target issue(s), `TD-NNN` entries, or accepted requirement specs and verify scope.
2. **Dependency analysis:** Map affected modules, `shared/*` callers, `.proto`/Kafka/DB contracts, and blocking prerequisites (`TD-001`, `TD-002`, `TD-011`).
3. **Task breakdown:** Split into small, reversible human-implemented slices. For refactoring items, complete the **mandatory 8-field refactoring brief** (`refactoring-planning`).
4. **Prioritization:** Rank tasks by risk, impact, dependencies, and complexity (`S`/`M`/`L`/`XL`); identify required human approval gates and verification strategies.
5. **GitHub publishing:** Check open+closed issues for duplicates (`github-governance-publishing`), pass the 5-point gate, and publish 10-field task issues linking parent/dependent issues.

## Quality Gate & Expected Output
Satisfy **Task Planning** and **GitHub Issue Publishing (5-point)** gates in `docs/ai/architecture/QUALITY_GATES_AND_DOD.md`. Output ordered task plan, dependency graph/table, approval gates, and published GitHub URLs.

## Stop Conditions
- Do NOT edit application source code, tests, or configs. Flag unresolved business/design ambiguities before finalizing `ACCEPTED` tasks.

## Related Skills
- `task-planning`, `refactoring-planning`, `dependency-analysis`, `test-strategy`, `github-governance-publishing`
