---
name: task-planning
description: >-
  Breaks approved requirements, GitHub Issues, or cross-module requests into small,
  dependency-ordered, prioritized tasks ready for human implementation and GitHub publishing.
  Never implements application code.
---

# Task Planning

## Purpose
Convert clarified requirements, findings, or issues into crisp, dependency-ordered, independently reviewable tasks that human engineers can implement safely.

## Activation Conditions
- Breaking down features, bugs, review follow-ups, security mitigations, or cross-module initiatives into actionable tasks.
- Prioritizing backlog work and mapping cross-service dependencies.

## Negative Activation Conditions
- Do NOT activate to modify application source code, write tests, or run implementation workflows.
- Use `refactoring-planning` specifically for behavior-preserving refactoring 8-field briefs.

## Required Context
- `AGENTS.md` and `.agents/rules/governance-boundaries.md`
- `docs/ai/context/CONTEXT_ENGINEERING_GUIDE.md`
- `docs/ai/decisions/` (ADRs) and target module files (read-only)
- Related open/closed GitHub Issues and `TECH_DEBT_REGISTER.md`

## Execution Procedure
1. Confirm objective, acceptance criteria, non-goals, and lifecycle state (`PROPOSED` → `DISCUSSION` → `ACCEPTED`).
2. Map affected Maven modules and cross-service contracts (`api-gateway`, `.proto`, Kafka events, DB schema).
3. Decompose work into small, cohesive, independently revertible human-implemented tasks.
4. Sequence tasks by dependency (`shared/odc-common-lib` `.proto` → provider → consumer → `api-gateway` → human tests → docs/verification).
5. Identify prerequisite approvals/blockers (breaking contracts, DB migrations, Docker/CI edits, `TD-001`/`TD-002` dependencies, non-prod perf test env `TD-011`).
6. Assign priority, complexity (`S`/`M`/`L`/`XL`), verification strategy, and draft 10-field GitHub Issue payloads for `github-governance-publishing`.

## Expected Output
- Dependency-ordered task table (scope, module, priority, complexity, blockers, acceptance criteria, verification strategy), approval gates, and draft GitHub Issue payloads.

## Validation Checklist
- [ ] Every module/file cited verified in repo (zero invented `project-docs` services/roles).
- [ ] Out-of-scope refactoring separated into standalone `refactoring-planning` proposals.
- [ ] Zero application code modified.

## Stop Conditions
- Stop and surface open questions when business rules remain ambiguous or conflicting designs require a human architecture decision/ADR.

## Related Skills
- `requirement-analysis`, `refactoring-planning`, `architecture-review`, `test-strategy`, `github-governance-publishing`, `workflow-task-planning`
