---
name: test-strategy
description: >-
  Analyzes test coverage gaps, prioritizes critical business flows, and designs/implements
  high-value unit (*Test.java) and integration (*IT.java) tests in odc-server. Use when adding
  tests, preparing for refactoring, or evaluating regression risk on a PR.
---

# Test Strategy

## Purpose
Build meaningful, maintainable regression protection prioritizing `odc-server`'s highest-risk business logic (baseline: only 10 skeletal `contextLoads()` tests).

## Activation Conditions
- Designing tests before refactoring or after bug fixes/features.
- Reviewing test coverage gaps across modules or PR diffs.
- Writing unit (`*Test.java`) or integration (`*IT.java`) tests when authorized.

## Negative Activation Conditions
- Do NOT activate to generate trivial getter/setter or mock-echoing tests purely to inflate JaCoCo percentages.

## Required Context
- `.agents/rules/testing.md`
- Target service classes, controllers, handlers, schedulers, and `pom.xml`
- `odc-parent/pom.xml` (Surefire/Failsafe/JaCoCo conventions; note Testcontainers BOM is commented out)

## Execution Procedure
1. Inventory existing tests in the target module (most services have only 1 `contextLoads()` test).
2. Rank uncovered scenarios by **risk × change frequency**:
   - Tier 1: `payment-service` (balances, disbursements, PayOS webhook verification), `user-service` (JWT/auth/RBAC), `api-gateway` (auth/rate-limit filters), outbox schedulers.
   - Tier 2: `project-service` state transitions, `email-service` OTP verification/expiry, `shared/odc-common` utilities (`JwtUtil`, `GenericSpecification`).
   - Tier 3: Standard CRUD pass-throughs, DTO mapping smoke checks.
3. Choose the lightest effective test type: JUnit 5 + Mockito unit tests for business rules, `@WebMvcTest`/slice tests for controllers/security filters, `*IT.java` (Failsafe/Testcontainers) only when real PostgreSQL/Kafka behavior matters.
4. Cover happy path, boundary conditions, null/invalid inputs, authorization denial, and idempotency/failure paths.
5. Execute targeted tests (`mvn -f odc-parent/pom.xml -pl ../<module> -am test`) and verify assertions actually fail if the invariant breaks.

## Expected Output
- Prioritized test matrix (scenario, risk, test type, status) + implemented test files (if authorized) + exact execution results (`Passed`/`Failed`/`Not executed`).

## Validation Checklist
- [ ] Naming follows Surefire (`*Test.java` / `*Tests.java`) and Failsafe (`*IT.java` / `*IntegrationTest.java`).
- [ ] Tests are deterministic and do not rely on external production DBs or live APIs.
- [ ] Unexecuted tests clearly report the blocker (e.g., missing Docker/Testcontainers alignment).

## Stop Conditions
- Do NOT edit `src/main/**` to work around test setup difficulties; escalate design/testability issues to the Orchestrator.

## Related Skills
- `safe-refactoring`, `code-review`, `refactoring-planning`
