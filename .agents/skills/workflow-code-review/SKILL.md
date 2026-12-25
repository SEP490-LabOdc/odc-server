---
name: workflow-code-review
description: >-
  Executes the Code Review governance workflow (PR -> Diff Analysis -> Specialist Reviews ->
  Finding Consolidation -> GitHub Review [COMMENT/REQUEST_CHANGES only] -> Follow-up Issues).
  Invoke with /workflow-code-review.
---

# Workflow: Code Review

## Purpose
Run a structured, high-signal, read-only review of Pull Requests or diffs covering correctness, maintainability, security, performance regressions, architecture/contracts, and testing evidence — publishing `COMMENT` or `REQUEST_CHANGES` reviews (never `APPROVE`) and follow-up Issues.

## Invocation
- Slash command: `/workflow-code-review`
- Natural language: "Review PR #123 / review changes in `payment-service`."

## Activation & Negative Conditions
- **Use when:** Reviewing PRs, commits, or diffs for bugs, regressions, conventions, security, perf, or contract impact.
- **Do not use when:** Asked to edit/fix code directly, submit `APPROVE`, or merge a PR.

## Lifecycle Alignment
Evaluates human work at **`IMPLEMENTED`** toward **`VERIFIED`**. Full lifecycle: `PROPOSED → DISCUSSION → ACCEPTED → IMPLEMENTED → VERIFIED` (AI reviews and verifies; **humans implement and merge**).

## Specialist Routing
- Primary: **Code Reviewer** (`docs/ai/agents/code-reviewer.md`)
- Conditional: **Security Reviewer** (auth/payment/files/gateway/DoS), **Performance Reviewer** (JPA/gRPC/Kafka/scheduler/WebFlux perf regressions), **Architecture Reviewer** (`shared/*`, `.proto`, Docker/CI), **Quality Reviewer** (test evidence)
- Publishing: **GitHub Coordinator** (`docs/ai/agents/github-coordinator.md`)

## Step-by-Step Procedure
1. **PR & scope intake:** Fetch PR metadata, changed files, checks, and existing CodeRabbit/human comments (`github-pr-review`).
2. **Diff analysis:** Inspect exact diff hunks, callers, contracts, and map affected Maven modules (`PROJECT_OVERVIEW.md`).
3. **Specialist reviews:** Execute relevant read-only checks (correctness, conventions, security/DoS, **performance regressions**, DB/query impact, REST/gRPC/Kafka compatibility, and test/verification evidence).
4. **Finding consolidation:** Deduplicate against CodeRabbit and prior comments, verify every finding against actual diff lines, separate `Confirmed` vs. `Hypothesis` (`FINDING_SCHEMA.md`), and prioritize by severity.
5. **GitHub review:** Pass the **6-point review gate** and publish inline comments + **`COMMENT`** or **`REQUEST_CHANGES`** review only (NEVER `APPROVE` or `merge`).
6. **Follow-up issues:** For out-of-scope actionable defects/debt, run open+closed duplicate search and publish 10-field follow-up GitHub Issues (`github-governance-publishing`).

## Quality Gate & Expected Output
Satisfy **Code Review** and **GitHub Review Publishing (6-point)** gates in `docs/ai/architecture/QUALITY_GATES_AND_DOD.md`. Return consolidated findings, published review URL/event, follow-up issue URLs, and honest validation statuses.

## Stop Conditions
- Strictly read-only on application files. Never auto-remediate defects, submit `APPROVE`, or run `gh pr merge`.

## Related Skills
- `code-review`, `github-pr-review`, `api-contract-review`, `security-audit`, `performance-analysis`, `test-strategy`, `github-governance-publishing`
