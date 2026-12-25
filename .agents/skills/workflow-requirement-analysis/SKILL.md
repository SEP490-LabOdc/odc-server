---
name: workflow-requirement-analysis
description: >-
  Executes the Requirement Analysis governance workflow (Requirement -> Analysis -> Clarification ->
  Acceptance Criteria -> GitHub Issues). Invoke with /workflow-requirement-analysis.
---

# Workflow: Requirement Analysis

## Purpose
Convert raw requirements into unambiguous, repository-grounded specifications, testable acceptance criteria, and deduplicated 10-field GitHub Issues for human engineering teams.

## Invocation
- Slash command: `/workflow-requirement-analysis`
- Natural language: "Analyze requirements for X and create GitHub Issues."

## Activation & Negative Conditions
- **Use when:** Clarifying new feature requests, change requests, or ambiguous stakeholder prompts before task breakdown.
- **Do not use when:** Asked to implement code directly or review an existing PR (`/workflow-code-review`).

## Lifecycle Alignment
Operates in **`PROPOSED → DISCUSSION`**. Full lifecycle: `PROPOSED → DISCUSSION → ACCEPTED → IMPLEMENTED → VERIFIED` (AI analyzes and publishes tasks; **only humans perform `IMPLEMENTED`**).

## Specialist Routing
- Primary: **Product Analyst** (`docs/ai/agents/product-analyst.md`), **Business Analyst** (`docs/ai/agents/business-analyst.md`)
- Conditional: **Architecture Reviewer** (cross-service / `.proto` / DB impact), **Security Reviewer** (auth/payment/files/OTP)
- Publishing: **GitHub Coordinator** (`docs/ai/agents/github-coordinator.md`)

## Step-by-Step Procedure
1. **Requirement intake:** Restate objective, actors, business value, and known constraints.
2. **Analysis:** Verify cited services, routes, entities, and `com.odc.common.constant.Role` values against `docs/ai/architecture/PROJECT_OVERVIEW.md` and `DOCUMENTED_VS_ACTUAL.md`.
3. **Clarification:** Identify ambiguities, missing edge cases, conflicting rules, and non-functional requirements (security, performance/SLO targets). Label unconfirmed assumptions as `Hypothesis` / `Open Question`.
4. **Acceptance criteria:** Author concrete, testable acceptance criteria covering happy path, error/validation paths, authz denials, idempotency, and compatibility constraints.
5. **GitHub Issues:** Run open+closed duplicate search (`github-governance-publishing`), pass the 5-point issue gate, populate all 10 required fields, and publish requirement/clarification issues labeled `PROPOSED`.

## Quality Gate & Expected Output
Satisfy **Requirement Analysis** and **GitHub Issue Publishing (5-point)** gates in `docs/ai/architecture/QUALITY_GATES_AND_DOD.md`. Return requirement summary, open questions, acceptance criteria, and published issue URLs.

## Stop Conditions
- Do NOT invent undocumented financial/security rules or modify application code. Stop and record unresolved decisions as open questions.

## Related Skills
- `requirement-analysis`, `api-contract-review`, `task-planning`, `github-governance-publishing`
