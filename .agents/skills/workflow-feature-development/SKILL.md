---
name: workflow-feature-development
description: >-
  Executes Workflow E (10-step Feature Development / Bug Fix workflow) from requirements and
  pattern review through planning, implementation, validation, security/perf review, docs, and PR
  prep. Invoke with /workflow-feature-development.
---

# Workflow E: Feature Development

## Purpose
Deliver cohesive features and bug fixes following `odc-server` conventions without introducing unapproved breaking changes or unrelated refactoring.

## Invocation
- Slash command: `/workflow-feature-development`
- Natural language: "Implement feature X in `project-service` / fix bug Y in `payment-service`."

## Activation & Negative Conditions
- **Use when:** Adding endpoints/events/business logic, fixing functional bugs, or evolving APIs within approved scope.
- **Do not use when:** Doing pure behavior-preserving refactoring (`/workflow-refactoring`) or read-only reviews (`/workflow-code-review`).

## Specialist Routing
- Primary: **Orchestrator** (`docs/ai/agents/orchestrator.md`, with `task-planning`), **Testing Agent** (`docs/ai/agents/testing-agent.md`)
- Conditional (see `docs/ai/agents/README.md`): **Architecture Agent** (cross-service / `.proto` / new dependencies), **Security Agent** (auth, payment, files, OTP), **Performance Agent** (queries/schedulers/gRPC), **Documentation Agent** (docs/ADR updates)

## Step-by-Step Procedure
1. **Analyze requirements:** Confirm acceptance criteria, edge cases, role permissions (`Role` enum), and out-of-scope boundaries.
2. **Identify impacted modules:** Use `docs/ai/context/CONTEXT_ENGINEERING_GUIDE.md` (include `odc-common-lib` / `api-gateway` if contracts change).
3. **Review existing patterns:** Follow `BaseEntity`, `ApiResponse<T>`, `GlobalExceptionHandler`, MapStruct/Lombok, and existing enums in the target service.
4. **Identify architectural constraints:** Check relevant ADRs, database-per-service rules, and backward compatibility (`api-contract-review`, `database-review`).
5. **Prepare an implementation plan:** Produce ordered steps, tests, risks, and approval gates (`task-planning`). Ask before breaking changes or schema migrations.
6. **Implement the feature:** Keep diff strictly scoped; log unrelated cleanup opportunities in `TECH_DEBT_REGISTER.md` instead of editing them.
7. **Validate behavior:** Write/run targeted tests (`test-strategy`, `./.agents/scripts/targeted-maven-check.sh`) and record honest statuses.
8. **Review security and performance impact:** Check AuthZ/BOLA, secrets (`secret-scan.sh`), N+1/tx scope, and edge cases.
9. **Update documentation:** Refresh `PROJECT_OVERVIEW.md` / ADRs / OpenAPI annotations only where contracts or architecture changed.
10. **Prepare the PR:** Draft complete PR summary using `.github/pull_request_template.md` (do NOT push/merge without authorization).

## Quality Gate & Expected Output
Satisfy **Feature Implementation / Bug Fix** & **Pull Request Readiness** gates in `docs/ai/architecture/QUALITY_GATES_AND_DOD.md`.

## Stop Conditions
- Stop and request approval if requirements conflict with existing invariants, require breaking `.proto`/REST/DB changes, or need new external dependencies/secrets.

## Related Skills
- `task-planning`, `api-contract-review`, `database-review`, `test-strategy`, `security-audit`, `documentation-maintenance`
