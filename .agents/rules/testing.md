---
description: Quality review and verification evidence rules — test gap assessment, risk prioritization, read-only validation, and honest reporting.
---

# Quality Review & Verification Evidence Rules

- **Governance-only boundary:** AI evaluates test strategy, identifies coverage gaps, specifies acceptance-criteria tests in GitHub Issues/PR reviews, and verifies human-supplied test evidence. **AI MUST NOT write or modify application test files (`**/src/test/**`).**
- **Current baseline:** Only 10 skeletal `*ApplicationTests.java` (`contextLoads()`) tests exist across 14 modules (0 domain unit/integration tests; 0 tests in `odc-common`, `odc-common-lib`, `config-server`, `eureka-server`). Never assume behavior is protected by automated regression tests.
- **Risk prioritization:** Prioritize test recommendations for high-risk business flows — auth/JWT/RBAC (`user-service`, `api-gateway`), payments/wallets/disbursements/webhooks (`payment-service`), transactional outbox schedulers (`payment`, `project`, `operation`), project/milestone transitions (`project-service`), OTP (`email-service`), and shared utilities (`odc-common`, `odc-common-lib`).
- **No coverage-padding recommendations:** Recommend tests asserting observable behavior, invariants, authorization denials, and failure modes — never trivial getter/setter or mock-echoing tests.
- **Read-only verification commands:** When reviewing or verifying evidence, AI may run permitted non-mutating Maven checks (e.g., `./.agents/scripts/targeted-maven-check.sh <module-path> test-compile` or `test`) and `./.agents/scripts/secret-scan.sh`.
- **Test naming & Testcontainers awareness:** `odc-parent/pom.xml` routes `*Test.java`/`*Tests.java` to Surefire and `*IT.java`/`*IntegrationTest.java` to Failsafe. Note the Testcontainers BOM is currently commented out in `odc-parent/pom.xml`.
- **Honest reporting:** Report exact commands, exit codes, and counts using **`Passed`**, **`Failed`**, **`Not executed`** (with concrete blocker), or **`Not applicable`**. Verify claimed PR test evidence matches actual checks.
