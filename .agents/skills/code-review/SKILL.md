---
name: code-review
description: >-
  Reviews Java/Spring Boot code and diffs in odc-server for correctness, bugs, edge cases,
  performance regressions, exception handling, maintainability, and conventions. Read-only;
  never submits APPROVE or modifies application code.
---

# Code Review

## Purpose
Catch real bugs, behavioral regressions, performance regressions, maintainability hazards, and convention violations while complementing `.coderabbit.yaml` automated checks.

## Activation Conditions
- Reviewing git diffs, commits, PRs, or target classes/services in `odc-server`.
- Checking human-implemented fixes or refactoring PRs against acceptance criteria or 8-field briefs.

## Negative Activation Conditions
- Do NOT activate for pure documentation prose edits or standalone Docker/CI audits (use `security-audit`).
- Do NOT modify application code, auto-remediate defects, or recommend `APPROVE`.

## Required Context
- `.agents/rules/coding-conventions.md` and `.agents/rules/governance-boundaries.md`
- `docs/ai/architecture/CODING_CONVENTIONS_AND_INVARIANTS.md`
- `docs/ai/context/FINDING_SCHEMA.md`
- Target diff or files + direct callers/DTOs/entities (read-only)

## Execution Procedure
1. Identify the exact change scope and affected modules (`git diff --name-only` or supplied PR file list).
2. Read modified methods along with callers, entity constraints, and transaction boundaries (`@Transactional`).
3. Check **correctness**: edge cases, null/Optional handling, currency rounding (`BigDecimal` in `payment-service`), state transitions, soft-delete (`isDeleted`) filtering, exception propagation.
4. Check **maintainability**: overly complex methods, duplicated domain logic, dead code, misleading names, deviation from `BaseEntity`/`ApiResponse<T>`/`GlobalExceptionHandler` or `com.odc.common.constant.*` enums.
5. Check **cross-cutting triggers**: auth/BOLA/DoS concerns (route to `security-audit`), **potential performance regressions** (N+1, loops calling DB/gRPC, missing pagination, channel leaks, WebFlux blocking → route to `performance-analysis`), contract drift (`api-contract-review`), and missing critical tests (`test-strategy`).
6. Prioritize correctness and safety over cosmetic style; skip repeating baseline CodeRabbit lint hints unless they carry real risk.
7. Recommend review action **`COMMENT`** or **`REQUEST_CHANGES`** only — **never `APPROVE`**. Identify out-of-scope actionable items as follow-up GitHub Issue candidates.

## Expected Output
- Findings sorted by severity per `docs/ai/context/FINDING_SCHEMA.md` (`Confirmed` vs. `Hypothesis`), inline comment candidates, recommended review action (`COMMENT` | `REQUEST_CHANGES`), test-gap notes, and follow-up issue candidates.

## Validation Checklist
- [ ] Every finding cites exact file path and line/method from the actual diff.
- [ ] Security, performance regression, and test implications explicitly evaluated.
- [ ] Review action is `COMMENT` or `REQUEST_CHANGES` (never `APPROVE`).

## Stop Conditions
- Strictly read-only on application files. Never modify code to fix review findings; create a GitHub Issue instead.

## Related Skills
- `github-pr-review`, `github-governance-publishing`, `security-audit`, `performance-analysis`, `api-contract-review`, `test-strategy`
