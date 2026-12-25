---
name: test-strategy
description: >-
  Assesses test coverage gaps, prioritizes critical business flows, specifies human-authored test
  expectations (*Test.java / *IT.java), and verifies test/performance evidence honestly in
  odc-server. Never writes or modifies application test files.
---

# Test Strategy (Quality Review)

## Purpose
Govern regression protection and verification quality across `odc-server` (baseline: only 10 skeletal `contextLoads()` tests) by identifying gaps, prioritizing high-risk flows, and auditing human-supplied verification evidence.

## Activation Conditions
- Reviewing test coverage gaps across modules, issues, or PR diffs.
- Defining test expectations inside GitHub Issues, task plans, or 8-field refactoring briefs.
- Verifying human-supplied test outputs and acceptance-criteria evidence during `IMPLEMENTED → VERIFIED`.

## Negative Activation Conditions
- **Do NOT write or modify application test files (`**/src/test/**`) or production code (`**/src/main/**`).**
- Do NOT recommend trivial getter/setter or mock-echoing tests purely to inflate JaCoCo coverage.

## Required Context
- `.agents/rules/testing.md` and `.agents/rules/governance-boundaries.md`
- Target service classes, controllers, handlers, schedulers, and PR evidence (read-only)
- `odc-parent/pom.xml` (Surefire/Failsafe/JaCoCo conventions; note Testcontainers BOM is commented out)

## Execution Procedure
1. Inventory existing tests in the target module (most services have only 1 `contextLoads()` test).
2. Rank uncovered scenarios by **risk × change frequency**:
   - Tier 1: `payment-service` (balances, disbursements, PayOS webhook verification), `user-service` (JWT/auth/RBAC), `api-gateway` (auth/rate-limit filters), outbox schedulers.
   - Tier 2: `project-service` state transitions, `email-service` OTP verification/expiry, `shared/odc-common` utilities (`JwtUtil`, `GenericSpecification`).
   - Tier 3: Standard CRUD pass-throughs, DTO mapping smoke checks.
3. Recommend the lightest effective human-authored test type: JUnit 5 + Mockito (`*Test.java` Surefire) for business logic, slice tests for controllers/security filters, `*IT.java` (Failsafe/Testcontainers) only when real PostgreSQL/Kafka behavior matters.
4. Specify required coverage: happy path, boundary conditions, null/invalid inputs, authorization denial, idempotency, failure modes, and performance acceptance criteria where applicable.
5. When verifying evidence, optionally run read-only checks (`./.agents/scripts/targeted-maven-check.sh <module> test-compile|test`) and verify claimed PR outputs match actual results (`Passed` / `Failed` / `Not executed` / `Not applicable`).

## Expected Output
- Prioritized test-gap matrix (scenario, risk, recommended test type, status), test acceptance-criteria checklist for GitHub Issues/reviews, and honest verification verdict.

## Validation Checklist
- [ ] Naming recommendations match Surefire (`*Test.java`/`*Tests.java`) and Failsafe (`*IT.java`).
- [ ] Zero files under `**/src/test/**` or `**/src/main/**` created or edited.
- [ ] Unexecuted tests explicitly record blockers (e.g., missing Docker/Testcontainers alignment).

## Stop Conditions
- Never claim unexecuted or human-omitted tests passed; keep items out of `VERIFIED` until evidence is complete.

## Related Skills
- `code-review`, `refactoring-planning`, `progress-tracking`, `performance-testing`, `github-governance-publishing`
