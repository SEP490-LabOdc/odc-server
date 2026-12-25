# Future Refactoring & Governance Hardening Roadmap

> **IMPORTANT:** This roadmap is a **planning artifact only**. **AI never executes application refactoring.** Every item requires human decision (`PROPOSED → DISCUSSION → ACCEPTED`), an 8-field refactoring brief (`.agents/rules/refactoring-safety.md`) for code changes, human implementation (`IMPLEMENTED`), and evidence verification (`VERIFIED`).

## Phase 0 — Security & Operational Baseline (P0 / Immediate Human Action)
- **Items:** `TD-002` (secrets externalization, rotation, Traefik hardening).
- **Goal:** Eliminate hardcoded credentials and insecure proxy flags before scaling automation or onboarding more developers.
- **Validation:** Secret scan passes cleanly; staging/local services boot using env vars; Traefik dashboard unreachable insecurely.
- **Rollback:** Retain previous secret manager version until service restart verifies connectivity.

## Phase 1 — Governance Enforcement, CI Safety Net & Quick Hygiene (P1)
- **Items:** `TD-010` (GitHub branch protection & least-privilege token scoping), `TD-006` (PR compile/test CI, shared-module path triggers, pin GitHub Action versions), `TD-011` (baseline SLOs, isolated perf harness & authorized non-prod env), `TD-003` (remove stale gateway routes after confirmation), `TD-008` (`odc-parent` `com.odc` coords & README alignment).
- **Goal:** Enforce server-side governance, prevent regressions from entering `main`, establish performance baselines, and remove misleading config/docs.
- **Validation:** Branch protection active on `main`; PR workflow runs green on test PR; `mvn -f odc-parent/pom.xml -B test-compile` passes; gateway route smoke test; baseline perf report (`18` fields) recorded.
- **Rollback:** Revert individual focused PRs (each item is its own human PR).

## Phase 2 — Test Safety Net for Critical Flows (`TD-001`, P1 Foundation)
- **Goal:** Build characterization and regression tests before restructuring business logic.
- **Recommended slice order:**
  1. `shared/odc-common` (`JwtUtil`, `GenericSpecification`, `EnumUtil`, `ApiResponse`).
  2. `domain-services/user-service` (auth, JWT issuance, RBAC guards).
  3. `domain-services/payment-service` (wallet mutations, PayOS webhook verification, disbursement & withdrawal invariants).
  4. Outbox schedulers (`payment`, `project`, `operation`) and `email-service` OTP verification.
  5. High-risk `project-service` milestone/closure state transitions.
- **Validation:** Surefire tests run deterministically in CI without external network dependencies.
- **Rollback:** Test-only PRs; zero runtime risk.

## Phase 3 — Reliability & Deployment Parity (P2)
- **Items:** `TD-004` (DB host default cleanup + incremental Flyway/Liquibase adoption), `TD-007` (reconcile `docker-compose.api.yml` and `config-server` deployment decision).
- **Goal:** Reproducible environments and safe schema evolution.
- **Validation:** Clean PostgreSQL startup with baseline migration + `ddl-auto: validate` in staging.
- **Rollback:** DB snapshot before migration rollout; keep `baseline-on-migrate` documented.

## Phase 4 — Cross-Cutting Maintainability Consolidation (P2)
- **Items:** `TD-005` (evaluate shared `JwtAuthenticationFilter` & standardize gRPC channel lifecycle / deadlines), plus ongoing debt surfaced via `/workflow-tech-debt-assessment`.
- **Goal:** Eliminate high-risk duplication across services **only after** Phase 2 tests exist and an ADR documents the shared design.
- **Validation:** Parity diff across all 9 services, unit/integration tests green, staging gRPC/auth smoke tests.
- **Rollback:** Migrate one service per PR so rollback is limited to a single service.

## Documentation Sync (`TD-009`, P3)
- Sync `SEP490-LabOdc/project-docs` with actual `odc-server` service topology and `Role` enum once team confirms roadmap scope.
