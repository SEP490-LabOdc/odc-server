# Refactoring Proposal Preparation Guide

> **Governance boundary:** AI prepares refactoring proposals, 8-field briefs, and GitHub Issues. **Human engineers implement all refactoring changes and merge PRs.** AI reviews the resulting PR and verifies evidence.

## 1. Before Preparing Any Refactoring Proposal

1. Pick **one** concrete item from [TECH_DEBT_REGISTER.md](../technical-debt/TECH_DEBT_REGISTER.md) and check sequencing in [REFACTORING_ROADMAP.md](../technical-debt/REFACTORING_ROADMAP.md).
2. Identify blocking prerequisites (e.g., `TD-002` secrets cleanup before strict CI gates; human-authored characterization tests from `TD-001` before consolidating `TD-005`).
3. Verify relevant ADRs in [docs/ai/decisions/](../decisions/README.md).

## 2. Step-by-Step Governance Flow

1. **Invoke `/workflow-task-planning`** (e.g., *"/workflow-task-planning prepare refactoring proposal for `TD-003` stale API Gateway routes"*).
2. **Produce the mandatory 8-field refactoring brief:**
   - Current problem (verified file paths & evidence)
   - Target improvement (measurable outcome)
   - Affected modules
   - Expected behavior (preserved invariants)
   - Compatibility requirements (REST, gRPC `.proto`, Kafka, DB)
   - Risks
   - Validation approach (required human characterization tests + Maven checks)
   - Rollback strategy
3. **Publish as a GitHub Issue** (via `github-governance-publishing` after open+closed duplicate search and 5-point gate) using `.github/ISSUE_TEMPLATE/refactoring_task.yml` (`PROPOSED`).
4. **Human decision & implementation (`DISCUSSION → ACCEPTED → IMPLEMENTED`):**
   - Team approves the proposal (and any `Proposed` ADR).
   - Human engineers implement one small, reversible slice per PR.
5. **AI review & verification (`IMPLEMENTED → VERIFIED`):**
   - Invoke `/workflow-code-review` on the human PR (`COMMENT` / `REQUEST_CHANGES` only — never `APPROVE`).
   - Run permitted read-only checks (`./.agents/scripts/targeted-maven-check.sh <module> test-compile|test`, `secret-scan.sh`).
   - Update `TECH_DEBT_REGISTER.md` once verification evidence is confirmed.

## 3. Recommended First Safe Proposals for Human Teams

1. **`TD-002` (P0):** Security hardening — move hardcoded secrets to env vars, rotate credentials, harden Traefik config.
2. **`TD-010` (P1):** Server-side governance enforcement — GitHub branch protection rulesets & fine-grained token scoping.
3. **`TD-003` (P1, S):** Remove stale `business-service` / `talent-pool-service` routes after confirming no external consumer.
4. **`TD-011` (P1, M):** Define baseline SLOs, select load-testing harness, and provision authorized non-prod benchmark environment.
5. **`TD-008` (P2, S):** Fix `com.labodc` → `com.odc` in `odc-parent/pom.xml` `<dependencyManagement>` and align `odc-parent/README.md`.
6. **`TD-001` Slice 1 (P1\*):** Human-authored unit test suite for `shared/odc-common` (`JwtUtil`, `GenericSpecification`, `EnumUtil`).
