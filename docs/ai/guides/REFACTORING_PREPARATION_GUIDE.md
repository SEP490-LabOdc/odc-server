# Future Refactoring Preparation Guide

Use this guide when transitioning from AI setup to actual, approved, incremental refactoring of `odc-server`.

## 1. Before Starting Any Refactor

1. Pick **one** concrete item from [TECH_DEBT_REGISTER.md](../technical-debt/TECH_DEBT_REGISTER.md) and check its sequencing in [REFACTORING_ROADMAP.md](../technical-debt/REFACTORING_ROADMAP.md).
2. Confirm any blocking prerequisite is addressed first (e.g., rotate/externalize secrets in `TD-002` before enabling strict CI secret gates; build targeted characterization tests from `TD-001` before consolidating `TD-005`).
3. Verify relevant ADRs in [docs/ai/decisions/](../decisions/README.md).

## 2. Step-by-Step Execution Flow

1. **Invoke `/workflow-refactoring`** (e.g., *"/workflow-refactoring plan TD-003 stale API Gateway routes"*).
2. **Review the 8-field refactoring brief:**
   - Current problem (file paths & evidence)
   - Target improvement
   - Affected modules
   - Expected behavior (preserved invariants)
   - Compatibility requirements (REST, gRPC `.proto`, Kafka, DB)
   - Risks
   - Validation approach
   - Rollback strategy
3. **Explicit approval gate:** Approve the plan (and any `Proposed` ADR) before any major, cross-service, `shared/*`, security, or schema edit begins.
4. **Execute one small slice:**
   - Add targeted characterization tests first for high-risk logic (`payment-service`, `user-service`, outbox schedulers, `project-service`).
   - Make minimal edits preserving existing contracts and `ApiResponse<T>` envelopes.
5. **Verify honestly:**
   ```bash
   ./.agents/scripts/targeted-maven-check.sh <module-path> test-compile
   ./.agents/scripts/targeted-maven-check.sh <module-path> test
   ./.agents/scripts/secret-scan.sh --changed
   ```
   (Remember: `odc-parent/pom.xml` has Testcontainers BOM commented out; mark DB-dependent tests `Not executed` with the blocker if Docker/DB is unavailable.)
6. **Review diff & update knowledge:** Check `git diff` for unrelated changes, update `TECH_DEBT_REGISTER.md`, and draft the PR using `.github/pull_request_template.md`.

## 3. Recommended First Safe Tasks (After Approval)

1. **`TD-002` (P0):** Security hardening — move hardcoded secrets to env vars, rotate credentials, harden Traefik config.
2. **`TD-003` (P1, S):** Remove stale `business-service` / `talent-pool-service` routes after confirming no external consumer.
3. **`TD-008` (P2, S):** Fix `com.labodc` → `com.odc` in `odc-parent/pom.xml` `<dependencyManagement>` and align `odc-parent/README.md`.
4. **`TD-001` Slice 1 (P1):** Add first unit test suite to `shared/odc-common` (`JwtUtil`, `GenericSpecification`, `EnumUtil`).
