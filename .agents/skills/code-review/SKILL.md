---
name: code-review
description: >-
  Reviews Java/Spring Boot code and diffs in odc-server for correctness, bugs, edge cases,
  exception handling, maintainability, and adherence to project conventions. Use when asked to
  review local changes, classes, services, or diffs (for GitHub PRs combine with github-pr-review).
---

# Code Review

## Purpose
Catch real bugs, behavioral regressions, maintainability hazards, and convention violations while avoiding duplicate low-value noise already covered by `.coderabbit.yaml`.

## Activation Conditions
- Reviewing local git diffs, modified files, feature implementations, or refactoring outputs.
- Checking code quality of a specific controller, service, repository, handler, or scheduler.

## Negative Activation Conditions
- Do NOT activate for pure documentation prose edits, Terraform/Docker-only reviews (use `security-audit`), or unapproved bulk reformatting.

## Required Context
- `.agents/rules/coding-conventions.md`
- `docs/ai/architecture/CODING_CONVENTIONS_AND_INVARIANTS.md`
- `docs/ai/context/FINDING_SCHEMA.md`
- Target diff or files + direct callers/DTOs/entities

## Execution Procedure
1. Identify the exact change scope and affected modules (`git diff --name-only` or supplied file list).
2. Read modified methods along with callers, entity constraints, and transaction boundaries (`@Transactional`).
3. Check **correctness**: edge cases, null/Optional handling, off-by-one/currency rounding (`BigDecimal` in `payment-service`), state transitions, soft-delete (`isDeleted`) filtering, exception propagation.
4. Check **maintainability**: overly complex methods, duplicated domain logic, dead code, misleading names, deviation from `BaseEntity`/`ApiResponse<T>`/`GlobalExceptionHandler` or `com.odc.common.constant.*` enums.
5. Check **cross-cutting triggers**: flag auth/BOLA concerns (route to `security-audit`), N+1/channel leaks/locking concerns (route to `performance-analysis`), contract drift (route to `api-contract-review`), and missing tests on critical paths (route to `test-strategy`).
6. Prioritize correctness and safety over cosmetic style; skip repeating baseline CodeRabbit lint hints unless they cause real risk.

## Expected Output
- Findings sorted by severity using `docs/ai/context/FINDING_SCHEMA.md` (`Confirmed` vs. `Hypothesis`).
- Summary verdict (`Approve` / `Approve with suggestions` / `Changes requested`) + testing gap notes.

## Validation Checklist
- [ ] Every finding cites exact file path and line/method.
- [ ] Suggested fixes preserve existing behavior and conventions.
- [ ] Security, performance, and test implications explicitly checked (even if `None`).

## Stop Conditions
- Stop editing code — this skill is read-only unless paired with an authorized implementation task.

## Related Skills
- `github-pr-review`, `security-audit`, `performance-analysis`, `api-contract-review`, `test-strategy`
