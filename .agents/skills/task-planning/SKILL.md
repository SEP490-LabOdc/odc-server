---
name: task-planning
description: >-
  Breaks complex feature, bug-fix, or cross-module engineering requests into scoped, ordered,
  verifiable implementation plans grounded in odc-server's architecture and constraints. Use before
  implementing multi-file or cross-service work.
---

# Task Planning

## Purpose
Turn ambiguous or multi-step requests into crisp, dependency-ordered plans with explicit risks, approvals, and verification steps before editing code.

## Activation Conditions
- Starting a new feature, non-trivial bug fix, cross-module change, or multi-step engineering request.
- Determining which specialists and skills are needed for an incoming task.

## Negative Activation Conditions
- Do NOT activate for trivial single-line edits or read-only factual lookups (and use `refactoring-planning` specifically for behavior-preserving refactors).

## Required Context
- `AGENTS.md` (routing matrix & mandatory rules)
- `docs/ai/context/CONTEXT_ENGINEERING_GUIDE.md` (minimal per-module context map)
- `docs/ai/decisions/` (ADRs) and relevant module files

## Execution Procedure
1. Clarify the exact objective, acceptance criteria, and out-of-scope boundaries (ask the user if critical business requirements are ambiguous).
2. Map affected Maven modules and cross-service contracts (`api-gateway`, `.proto`, Kafka events, DB schema).
3. Select the minimum required specialists and skills (do NOT invoke every specialist unnecessarily).
4. Sequence steps considering dependencies (e.g., `shared/odc-common-lib` `.proto` → provider → consumer → `api-gateway` → tests → docs).
5. Identify approval gates (breaking changes, DB migrations, Docker/CI edits, major refactors, dependency upgrades).
6. Define concrete verification commands (`targeted-maven-check.sh`, `secret-scan.sh`, manual smoke checks) and rollback notes.

## Expected Output
- Concise, numbered implementation plan covering: scope, non-goals, affected modules, step sequence, approval gates, risks, and validation commands.

## Validation Checklist
- [ ] Every module/file cited verified in repo (no invented services/roles from `project-docs`).
- [ ] Out-of-scope refactoring explicitly deferred to `TECH_DEBT_REGISTER.md`.
- [ ] Verification strategy is concrete and honest about environment limits.

## Stop Conditions
- Stop and request user clarification or approval when business rules are ambiguous, multiple conflicting designs exist, or an approval gate applies.

## Related Skills
- `refactoring-planning`, `architecture-review`, `test-strategy`, `api-contract-review`
