---
name: requirement-analysis
description: >-
  Analyzes incoming product and technical requirements for odc-server, detects ambiguities and
  missing rules, maps Role permissions and affected modules, defines testable acceptance criteria,
  and drafts 10-field GitHub Issues without implementing code.
---

# Requirement Analysis

## Purpose
Transform raw, ambiguous, or high-level engineering requests into clear, verifiable, repository-grounded specifications and actionable GitHub Issues for human implementation.

## Activation Conditions
- Incoming feature requests, change requests, or problem statements needing clarification and acceptance criteria.
- Breaking down business requirements before task planning or GitHub Issue publishing.

## Negative Activation Conditions
- Do NOT activate to write application source code, modify tests, or run a code/security review on an existing PR.

## Required Context
- `docs/ai/architecture/PROJECT_OVERVIEW.md` (actual 14 modules)
- `docs/ai/architecture/DOCUMENTED_VS_ACTUAL.md` (verify cited services/roles exist)
- `docs/ai/architecture/CODING_CONVENTIONS_AND_INVARIANTS.md` (`Role` enum & domain invariants)
- Relevant ADRs in `docs/ai/decisions/` and target module files (read-only)

## Execution Procedure
1. Restate the objective, target users/actors, and business value.
2. Verify every mentioned service, route, entity, and role against actual `odc-server` files (never assume `project-docs` matches code).
3. Map permissions strictly to `com.odc.common.constant.Role` and identify affected Maven modules + REST/gRPC/Kafka/DB contracts.
4. Surface all ambiguities, conflicting rules, edge cases, failure modes, and missing non-functional constraints (security, performance, SLOs).
5. Define explicit **non-goals / out-of-scope boundaries**.
6. Author concrete, **testable acceptance criteria** covering happy path, validation/error paths, authorization denials, idempotency, and audit/soft-delete invariants.
7. Draft structured 10-field GitHub Issue payload(s) with lifecycle status `PROPOSED` (mark unconfirmed rules as `Hypothesis` / `Open Question`).

## Expected Output
- Requirement clarity summary, ambiguity/open-question list, `Role`/module/contract impact map, testable acceptance criteria, and draft 10-field GitHub Issue payload(s).

## Validation Checklist
- [ ] Every cited module, contract, and role verified in actual repo files.
- [ ] Acceptance criteria are concrete and objectively testable.
- [ ] Ambiguities are explicitly flagged instead of silently guessed.
- [ ] Lifecycle stage labeled `PROPOSED` (human confirmation required before `ACCEPTED`).

## Stop Conditions
- Do NOT invent undocumented financial, payment, or security rules; stop and record them as open questions for human stakeholders.

## Related Skills
- `task-planning`, `api-contract-review`, `github-governance-publishing`, `workflow-requirement-analysis`
