---
name: workflow-refactoring
description: >-
  Executes Workflow D (11-step Safe Refactoring workflow) from problem analysis and 8-field plan
  through approval, incremental implementation, verification, docs update, and PR summary.
  Invoke with /workflow-refactoring.
---

# Workflow D: Refactoring

## Purpose
Execute incremental, behavior-preserving refactoring safely across `odc-server` with explicit approval gates and verifiable rollback plans.

## Invocation
- Slash command: `/workflow-refactoring`
- Natural language: "Plan / execute refactoring for `TD-005` / simplify `ProjectServiceImpl`."

## Activation & Negative Conditions
- **Use when:** Reducing technical debt, removing duplication, simplifying complexity, or restructuring code while preserving behavior.
- **Do not use when:** Changing business rules or adding product features (use `/workflow-feature-development`).

## Specialist Routing
- Phase 1–5 (Planning): **Architecture Agent** (`docs/ai/agents/architecture-agent.md`), **Refactoring Agent** (`docs/ai/agents/refactoring-agent.md`), **Testing Agent** (`docs/ai/agents/testing-agent.md`)
- Step 6 & Step 11 (Approval Gate & PR Summary): **Orchestrator** (`docs/ai/agents/orchestrator.md`)
- Phase 7–9 (Authorized Execution): **Refactoring Agent** (single-writer), **Testing Agent**, **Code Review Agent** (`docs/ai/agents/code-review-agent.md`)
- Phase 10 (Knowledge): **Documentation Agent** (`docs/ai/agents/documentation-agent.md`)

## Step-by-Step Procedure
1. **Understand the refactoring request:** Clarify goal, non-goals, and debt ID (`TD-NNN`) if applicable.
2. **Analyze existing behavior:** Inspect actual code, callers, and business invariants (`CODING_CONVENTIONS_AND_INVARIANTS.md`).
3. **Identify affected dependencies:** Trace callers across all 14 modules, `api-gateway`, `.proto`, Kafka events, and DB entities.
4. **Assess risks:** Check missing test coverage (`TD-001`), concurrency, transaction scope, and contract impact.
5. **Prepare an implementation plan:** Complete the mandatory **8-field refactoring brief** (`refactoring-planning` skill) sliced incrementally.
6. **Request approval for significant changes:** **HARD GATE** — pause and obtain explicit user approval before major, cross-service, `shared/*`, security, or schema refactors.
7. **Implement incrementally:** Apply one small slice via `safe-refactoring`, adding characterization tests first where high risk.
8. **Run relevant validation:** Execute `./.agents/scripts/targeted-maven-check.sh` and `./.agents/scripts/secret-scan.sh`; record exact status honestly.
9. **Review the resulting diff:** Confirm zero unrelated edits, preserved behavior, and clean error handling (`code-review`).
10. **Update documentation:** Update `TECH_DEBT_REGISTER.md`, affected `docs/ai/architecture/` docs, and ADRs if architecture changed.
11. **Prepare the PR summary:** Draft description using `.github/pull_request_template.md` (do NOT push/open PR without authorization).

## Quality Gate & Expected Output
Satisfy **Refactoring Task** & **Pull Request Readiness** gates in `docs/ai/architecture/QUALITY_GATES_AND_DOD.md`.

## Stop Conditions
- Stop at Step 6 for approval on significant refactors. Stop immediately during Step 7–8 if behavior diverges or unexpected cross-module coupling appears.

## Related Skills
- `refactoring-planning`, `safe-refactoring`, `test-strategy`, `code-review`, `documentation-maintenance`, `technical-debt-management`
