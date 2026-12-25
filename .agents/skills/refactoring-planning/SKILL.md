---
name: refactoring-planning
description: >-
  Creates safe, incremental, behavior-preserving refactoring plans with the mandatory 8-field brief
  before any code edits. Use when preparing to clean up technical debt, reduce duplication, or
  restructure modules in odc-server.
---

# Refactoring Planning

## Purpose
Produce an approval-ready, risk-managed refactoring plan before touching production code, preventing regressions across `odc-server`'s low-test-coverage services.

## Activation Conditions
- Planning remediation of a `TECH_DEBT_REGISTER.md` item (`TD-001`–`TD-009`) or roadmap phase.
- Designing duplication removal (e.g., `JwtAuthenticationFilter`, `GrpcConfig`), complex method splits, or boundary cleanups.

## Negative Activation Conditions
- Do NOT activate when executing an already-approved refactoring plan (use `safe-refactoring`) or writing new product features (use `task-planning`).

## Required Context
- `.agents/rules/refactoring-safety.md`
- `docs/ai/technical-debt/TECH_DEBT_REGISTER.md` and `REFACTORING_ROADMAP.md`
- Relevant ADRs in `docs/ai/decisions/`
- Exact target files and callers (including downstream consumers if `shared/*` is involved)

## Execution Procedure
1. Verify current behavior and callers across affected modules (including `api-gateway`, gRPC `.proto`, Kafka consumers).
2. Identify missing regression protection (`TD-001`) and specify characterization tests required *before* editing.
3. Complete the **mandatory 8-field brief**:
   - Current problem (with file paths/evidence)
   - Target improvement
   - Affected modules
   - Expected behavior (invariants preserved)
   - Compatibility requirements (REST, gRPC, Kafka, DB)
   - Risks
   - Validation approach
   - Rollback strategy
4. Slice work into small, independently reviewable and revertible steps (e.g., one service per PR for cross-cutting changes).
5. Explicitly mark whether user approval or a `Proposed` ADR is required before implementation begins.

## Expected Output
- Completed 8-field refactoring brief, ordered incremental slice plan, prerequisite test list, and approval prompt.

## Validation Checklist
- [ ] All 8 mandatory fields populated with real repo paths.
- [ ] No business logic changes snuck into the plan.
- [ ] Rollback path works cleanly per slice.

## Stop Conditions
- Do NOT edit application source files during planning. Pause for explicit user approval on major/cross-service plans.

## Related Skills
- `safe-refactoring`, `architecture-review`, `test-strategy`, `technical-debt-management`
