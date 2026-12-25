---
description: Testing standards, targeted Maven execution, regression protection, and honest verification rules for odc-server.
---

# Testing Rules

- **Current baseline:** Only 10 skeletal `*ApplicationTests.java` (`contextLoads()`) tests exist across 14 modules (0 domain unit/integration tests; 0 tests in `odc-common`, `odc-common-lib`, `config-server`, `eureka-server`). Do not assume existing code is covered by automated regression tests.
- **Prioritize high-risk logic:** Focus new tests on critical business flows — authentication/JWT/RBAC (`user-service`, `api-gateway`), payments/wallets/disbursements/webhooks (`payment-service`), transactional outbox schedulers (`payment`, `project`, `operation`), project/milestone state transitions (`project-service`), OTP verification (`email-service`), and shared utilities/specifications (`odc-common`, `odc-common-lib`).
- **No meaningless tests:** Do not generate trivial getter/setter or mock-echoing tests solely to inflate JaCoCo numbers. Every test must assert observable behavior, invariants, or failure modes.
- **Targeted execution:** Prefer module-scoped Maven commands over rebuilding all 14 modules:
  - `./.agents/scripts/targeted-maven-check.sh <module-path> test-compile`
  - `mvn -f odc-parent/pom.xml -pl ../<module-path> -am test` (use `-am` when `shared/*` changed).
- **Test naming & Maven plugins:** `odc-parent/pom.xml` routes `*Test.java` / `*Tests.java` to Surefire (unit tests) and `*IT.java` / `*IntegrationTest.java` to Failsafe (integration tests). Follow that convention.
- **Testcontainers awareness:** Testcontainers PostgreSQL is declared in several service POMs, but `odc-parent/pom.xml` has the Testcontainers BOM commented out — verify Docker availability and effective versions before assuming integration tests can run.
- **Honest reporting:** Report exact commands run, exit codes, and counts. If tests cannot run (missing DB, Docker, env vars, credentials), mark them **`Not executed`** with the concrete blocker — never claim they passed.
