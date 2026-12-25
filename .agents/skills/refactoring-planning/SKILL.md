---
name: refactoring-planning
description: >-
  Creates approval-ready, incremental, behavior-preserving refactoring proposals with the mandatory
  8-field brief for human implementation in odc-server. Never executes code refactoring directly.
---

# Refactoring Planning

## Purpose
Produce rigorous, risk-managed refactoring proposals and GitHub Issues for human engineers, preventing regressions across `odc-server`'s low-test-coverage services.

## Activation Conditions
- Planning remediation proposals for `TECH_DEBT_REGISTER.md` items (`TD-001`–`TD-011`) or roadmap phases.
- Proposing duplication removal (e.g., `JwtAuthenticationFilter`, `GrpcConfig`), complex method splits, or boundary cleanups.

## Negative Activation Conditions
- Do NOT activate to modify application source code, execute refactoring directly, or write application tests.
- Do NOT activate for new product features (use `requirement-analysis` / `task-planning`).

## Required Context
- `.agents/rules/refactoring-safety.md` and `.agents/rules/governance-boundaries.md`
- `docs/ai/technical-debt/TECH_DEBT_REGISTER.md` and `REFACTORING_ROADMAP.md`
- Relevant ADRs in `docs/ai/decisions/`
- Exact target files and callers (read-only)

## Execution Procedure
1. Verify current behavior and callers across affected modules (`api-gateway`, gRPC `.proto`, Kafka consumers, DB entities).
2. Identify missing regression protection (`TD-001`) and specify required human-authored characterization tests *before* refactoring edits.
3. Complete the **mandatory 8-field brief**:
   - Current problem (with verified file paths/evidence)
   - Target improvement (measurable outcome)
   - Affected modules
   - Expected behavior (invariants preserved)
   - Compatibility requirements (REST, gRPC, Kafka, DB)
   - Risks
   - Validation approach
   - Rollback strategy
4. Slice work into small, independently reviewable and revertible human PRs (e.g., one service per PR for cross-cutting changes).
5. Flag whether an ADR proposal or human approval gate is required and prepare a 10-field GitHub Issue payload (`PROPOSED`).

## Expected Output
- Completed 8-field refactoring brief, ordered incremental slice plan, prerequisite test checklist, and draft GitHub Issue payload for `github-governance-publishing`.

## Validation Checklist
- [ ] All 8 mandatory fields populated with real repo paths.
- [ ] No business logic changes snuck into the refactoring proposal.
- [ ] Rollback path works cleanly per slice; zero application files edited.

## Stop Conditions
- Stop after producing the plan and issue proposal; never attempt to implement refactoring slices directly.

## Related Skills
- `task-planning`, `architecture-review`, `test-strategy`, `technical-debt-management`, `github-governance-publishing`
