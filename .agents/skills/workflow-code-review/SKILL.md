---
name: workflow-code-review
description: >-
  Executes Workflow A (9-step end-to-end Code Review) for local diffs, modules, or GitHub PRs
  in odc-server. Invoke with /workflow-code-review or when requesting a comprehensive code review.
---

# Workflow A: Code Review

## Purpose
Run a structured, high-signal, read-only code review covering correctness, maintainability, security, performance, and testing without duplicating `.coderabbit.yaml` noise.

## Invocation
- Slash command: `/workflow-code-review`
- Natural language: "Review my diff / PR #123 / changes in `payment-service`."

## Activation & Negative Conditions
- **Use when:** Reviewing local diffs, commits, PRs, or target classes/services.
- **Do not use when:** Asked to write/refactor code directly or run a standalone full-system security audit (`/workflow-security-audit`).

## Specialist Routing
- Primary: **Code Review Agent** (`docs/ai/agents/code-review-agent.md`)
- Conditional: **Security Agent** (auth/payment/file/gateway changes), **Performance Agent** (JPA/gRPC/Kafka/scheduler changes), **Architecture Agent** (`shared/*` or `.proto` changes)

## Step-by-Step Procedure
1. **Understand change scope:** Inspect diff / PR file list and objective (never guess context).
2. **Identify affected components:** Map files to the 14 Maven modules (`docs/ai/architecture/PROJECT_OVERVIEW.md`).
3. **Load code review rules:** Apply `.agents/rules/coding-conventions.md` + `docs/ai/architecture/CODING_CONVENTIONS_AND_INVARIANTS.md` + `code-review` skill.
4. **Analyze correctness:** Verify business rules, edge cases, null handling, transactions, soft deletes, and exceptions.
5. **Evaluate maintainability:** Check complexity, duplication, dead code, naming, and enum/envelope conventions (complement CodeRabbit).
6. **Check security implications:** Apply targeted checks from `.agents/rules/security.md` (AuthN/AuthZ, BOLA, secrets, injection).
7. **Check performance implications:** Apply targeted checks from `.agents/rules/performance.md` (N+1, gRPC inside tx, locking).
8. **Review testing impact:** Identify critical untested paths using `.agents/rules/testing.md`.
9. **Produce actionable findings:** Consolidate findings per `docs/ai/context/FINDING_SCHEMA.md` with severity, file references, recommendations, and overall verdict (`Approve` / `Approve with suggestions` / `Changes requested`).

## Quality Gate & Expected Output
Satisfy **Code Review** gate in `docs/ai/architecture/QUALITY_GATES_AND_DOD.md`. End with validation statuses and a concise `HANDOFF_TEMPLATE.md` block if follow-up edits are needed.

## Stop Conditions
- Do not modify files or post GitHub PR comments/reviews without explicit user authorization.

## Related Skills
- `code-review`, `github-pr-review`, `api-contract-review`, `security-audit`, `performance-analysis`, `test-strategy`
