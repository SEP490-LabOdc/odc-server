# Technical Debt Register — `SEP490-LabOdc/odc-server`

> **Baseline date:** 2026-12-25. Populated strictly with **Confirmed** findings from Phase 1 read-only repository discovery. **No remediation has been executed yet.** Zero secret values are recorded here.
> Scores use `Priority Score = (R * 3 + I * 2 + D) / E` with `S=1.5, M=2.0, L=3.5, XL=5.0` (see [README.md](README.md)).

## Summary Table

| ID | Title | Category | Severity | Complexity | (R,I,D,E) | Score / Tier | Status |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `TD-001` | Zero domain unit/integration tests across 14 modules | Testing | High | XL | (4,5,3,5.0) | 5.0 / P1* | Open |
| `TD-002` | Hardcoded credential/secret literals & insecure proxy defaults | Security | Critical | M | (5,5,3,2.0) | 14.0 / P0 | Open |
| `TD-003` | Stale API Gateway routes (`business-service`, `talent-pool-service`) | Architecture | Medium | S | (2,3,0,1.5) | 8.0 / P1 | Open |
| `TD-004` | Hibernate `ddl-auto: update` & hardcoded DB host fallback without migrations | Reliability | High | L | (4,4,1,3.5) | 6.0 / P2 | Open |
| `TD-005` | Duplicated `JwtAuthenticationFilter` (9x) & manual `ManagedChannel` wiring | Maintainability | Medium | L | (3,3,1,3.5) | 4.6 / P2 | Open |
| `TD-006` | CI/CD gaps (no PR tests, missing `shared/*` triggers, unpinned SSH action) | Infrastructure | High | M | (4,4,2,2.0) | 11.0 / P1 | Open |
| `TD-007` | Incomplete `docker-compose.api.yml` & missing `config-server` Dockerfile | Infrastructure | Medium | M | (2,3,1,2.0) | 6.5 / P2 | Open |
| `TD-008` | Parent POM coordinate mismatch (`com.labodc` vs `com.odc`) & missing documented profiles | Documentation | Low | S | (1,2,0,1.5) | 4.7 / P2 | Open |
| `TD-009` | Architecture doc drift vs. `SEP490-LabOdc/project-docs` | Documentation | Low | S | (1,1,0,1.5) | 3.3 / P3 | Open |
| `TD-010` | Missing GitHub branch protection & token scoping for server-side governance | Security | Medium | S | (3,3,1,1.5) | 10.7 / P1 | Open |
| `TD-011` | Missing baseline performance SLOs, load harness & non-prod benchmark env | Performance | Medium | M | (3,3,1,2.0) | 8.0 / P1 | Open |

*\*`TD-001` scores 5.0 (P2 by formula) and is elevated to **P1\*** because it blocks safe refactoring across `payment-service`, `project-service`, and `user-service` (incremental delivery starts small per module).*

---

## Detailed Entries

### `TD-001` — Minimal automated test coverage across all 14 Maven modules
- **Category:** Testing | **Severity:** High | **Complexity:** XL | **Inputs:** `(R=4, I=5, D=3, E=5.0)` → **5.0 / P1\*** | **Status:** Open
- **Affected Module:** Repository-wide (all 14 modules; 0 tests in `shared/odc-common`, `shared/odc-common-lib`, `infrastructure/config-server`, `infrastructure/eureka-server`)
- **Description:** Only 10 skeletal `*ApplicationTests.java` (`contextLoads()`) files exist. No unit or integration tests cover authentication, payments, disbursements, outbox schedulers, or project state transitions.
- **Evidence:** File scan across `**/src/test/**/*.java` (10 files total); `odc-parent/pom.xml` has Testcontainers BOM commented out (lines 279–285).
- **Impact:** High regression risk during feature work and refactoring; prevents automated verification in CI.
- **Recommended Action:** Incrementally add JUnit 5 + Mockito unit tests starting with `shared/odc-common`, `payment-service` core flows, `user-service` auth, and outbox schedulers; evaluate re-enabling Testcontainers BOM.
- **Dependencies:** Pairs with `TD-006` (PR CI execution).

### `TD-002` — Hardcoded credential/secret literals & insecure Traefik defaults
- **Category:** Security | **Severity:** Critical | **Complexity:** M | **Inputs:** `(R=5, I=5, D=3, E=2.0)` → **14.0 / P0** | **Status:** Open
- **Affected Module:** `docker/`, `infrastructure/`, `domain-services/` config files
- **Description:** Configuration files contain hardcoded credential/default secret literals (values intentionally omitted), plus Traefik dashboard insecure mode and basic-auth default credentials.
- **Evidence:** `docker/docker-compose.db.yml` (`POSTGRES_PASSWORD` literal), `docker/traefik/traefik.yml` (`api.insecure: true`, `debug: true`), `docker/traefik/dynamic_conf.yml` (default basic-auth entry), and multiple `src/main/resources/application*.yml` files flagged with non-placeholder secret/password/key literals (exact values NOT reproduced).
- **Impact:** Credential disclosure via repository access, unauthorized DB/proxy/dashboard access (OWASP A05/A07, CWE-798).
- **Recommended Action:** Move all secrets to environment variables / secret manager, rotate any exposed credentials, disable `api.insecure` and `debug` in prod Traefik config, and add secret scanning in CI after cleanup.
- **Dependencies:** Blocks enabling strict CI secret-scan gates without false positives; requires owner approval for prod env rotation.

### `TD-003` — Stale API Gateway routes referencing non-existent services
- **Category:** Architecture | **Severity:** Medium | **Complexity:** S | **Inputs:** `(R=2, I=3, D=0, E=1.5)` → **8.0 / P1** | **Status:** Open
- **Affected Module:** `infrastructure/api-gateway`
- **Description:** Routes `business-service` (`/api/v1/businesses/**`) and `talent-pool-service` (`/api/v1/talents/**`) point to Eureka IDs that have no corresponding modules in `odc-server`.
- **Evidence:** `infrastructure/api-gateway/src/main/resources/application.yml`.
- **Impact:** Misleading routing table, dead circuit-breaker configuration, and confusion for developers/agents.
- **Recommended Action:** Confirm no external deployment hosts those services, then remove stale routes and circuit breakers.
- **Dependencies:** Verify with team / Eureka registry before removal.

### `TD-004` — Schema auto-update (`ddl-auto: update`) and config inconsistencies without migrations
- **Category:** Reliability | **Severity:** High | **Complexity:** L | **Inputs:** `(R=4, I=4, D=1, E=3.5)` → **6.0 / P2** | **Status:** Open
- **Affected Module:** All 8 DB-backed services (`domain-services/*`, `infrastructure/file-service`)
- **Description:** All DB services default to `ddl-auto: ${JPA_DDL_AUTO:update}` with no Flyway or Liquibase migrations. Additionally, `payment-service` defaults `DB_HOST` to a hardcoded public IP address and `operation-service` references `${DB_PROJECT_NAME:operation_db}`.
- **Evidence:** Respective `src/main/resources/application.yml` files (`domain-services/payment-service/src/main/resources/application.yml`, `domain-services/operation-service/src/main/resources/application.yml`, etc.).
- **Impact:** Risk of silent/destructive schema drift in production, non-reproducible environments, and accidental connection to a remote DB during local development.
- **Recommended Action:** Replace hardcoded `DB_HOST` default with `localhost` (or required env var), fix `operation-service` env var name safely (coordinate with VPS `.env`), then adopt Flyway/Liquibase incrementally with `ddl-auto: validate` in prod.
- **Dependencies:** Requires backup & VPS env coordination before prod rollout.

### `TD-005` — Duplicated `JwtAuthenticationFilter` (9x) and manual `ManagedChannel` wiring
- **Category:** Maintainability | **Severity:** Medium | **Complexity:** L | **Inputs:** `(R=3, I=3, D=1, E=3.5)` → **4.6 / P2** | **Status:** Open
- **Affected Module:** `shared/odc-common`, `shared/odc-common-lib`, 7 domain services, `infrastructure/email-service`, `infrastructure/file-service`
- **Description:** `JwtAuthenticationFilter.java` is copied across 9 servlet services; manual `ManagedChannel` setup/references appear across 7 modules (`5` service `GrpcConfig` classes in `company`, `payment`, `project`, `user`, `email`, plus `NotificationHandler` in `notification-service` and `CommonGrpcConfig` in `odc-common-lib`).
- **Evidence:** See security/gRPC inventory in `docs/ai/architecture/PROJECT_OVERVIEW.md` and file paths under `*/security/JwtAuthenticationFilter.java` and `*/config/GrpcConfig.java`.
- **Impact:** Security fixes to JWT parsing must be applied in 9 places; ad-hoc `ManagedChannel` usage risks inconsistent deadlines, TLS, or resource leaks.
- **Recommended Action:** Diff all 9 `JwtAuthenticationFilter` implementations to verify behavior parity before considering a shared starter/filter in `odc-common`. Audit `ManagedChannel` bean reuse/shutdown/deadlines before consolidating with `net.devh` `@GrpcClient` or `CommonGrpcConfig`.
- **Dependencies:** Should follow characterization tests (`TD-001`) and an approved ADR.

### `TD-006` — CI/CD gaps (no PR build/test job, missing path triggers, unpinned actions)
- **Category:** Infrastructure | **Severity:** High | **Complexity:** M | **Inputs:** `(R=4, I=4, D=2, E=2.0)` → **11.0 / P1** | **Status:** Open
- **Affected Module:** `.github/workflows/ci-cd.yml`, `.github/workflows/manual-rebuild.yml`
- **Description:** `ci-cd.yml` runs only on `push` to `main` (no PR check), omits `shared/**`, `odc-parent/**`, and `infrastructure/config-server/**` path filters, uses `actions/checkout@v3` and unpinned `appleboy/ssh-action@master`, and runs `docker system prune -af`. `manual-rebuild.yml` omits 5 modules (`project`, `payment`, `operation`, `file`, `config-server`).
- **Evidence:** `.github/workflows/ci-cd.yml`, `.github/workflows/manual-rebuild.yml`.
- **Impact:** Broken builds can reach `main`; changes in `odc-common`/`odc-common-lib` do not trigger dependent rebuilds; unpinned `@master` action creates supply-chain risk.
- **Recommended Action:** Add a PR build/test workflow, add shared-module rebuild rules, align `manual-rebuild.yml` service matrix, and pin GitHub Action versions.
- **Dependencies:** Requires repository owner approval to edit `.github/workflows/`.

### `TD-007` — Incomplete `docker-compose.api.yml` and missing `config-server` Dockerfile
- **Category:** Infrastructure | **Severity:** Medium | **Complexity:** M | **Inputs:** `(R=2, I=3, D=1, E=2.0)` → **6.5 / P2** | **Status:** Open
- **Affected Module:** `docker/docker-compose.api.yml`, `infrastructure/config-server/`
- **Description:** `docker-compose.api.yml` only defines 6 services (missing `project-service`, `payment-service`, `operation-service`, `email-service`, `file-service`, `config-server`). `infrastructure/config-server` has no `Dockerfile`.
- **Evidence:** `docker/docker-compose.api.yml` and module tree scan.
- **Impact:** Local compose does not mirror full 14-module architecture; VPS deployment topology may live outside the repository.
- **Recommended Action:** Document or reconcile the actual production compose topology (without committing secrets) and confirm whether `config-server` is deployed.
- **Dependencies:** Confirm VPS `/var/labodc/external/docker-compose.api.yml` ownership first.

### `TD-008` — Parent POM `dependencyManagement` groupId mismatch & missing documented profiles
- **Category:** Documentation | **Severity:** Low | **Complexity:** S | **Inputs:** `(R=1, I=2, D=0, E=1.5)` → **4.7 / P2** | **Status:** Open
- **Affected Module:** `odc-parent/pom.xml`, `odc-parent/README.md`
- **Description:** `odc-parent/pom.xml` lines 309–319 declare `com.labodc:odc-common` and `com.labodc:odc-common-lib` in `<dependencyManagement>`, while actual modules inherit `com.odc`. `odc-parent/README.md` documents `dev`, `test`, `prod`, and `docker` Maven profiles not defined in `odc-parent/pom.xml`.
- **Evidence:** `odc-parent/pom.xml` (lines 309–319), `odc-parent/README.md`.
- **Impact:** Misleading build instructions and dead dependency management entries.
- **Recommended Action:** Update `<dependencyManagement>` groupId to `com.odc` (after checking all service POMs) and align `odc-parent/README.md` with actual POM configuration.
- **Dependencies:** None (verify with `mvn -f odc-parent/pom.xml validate`).

### `TD-009` — Documentation drift between `SEP490-LabOdc/project-docs` and `odc-server`
- **Category:** Documentation | **Severity:** Low | **Complexity:** S | **Inputs:** `(R=1, I=1, D=0, E=1.5)` → **3.3 / P3** | **Status:** Open
- **Affected Module:** `project-docs` (external repo) vs. `odc-server`
- **Description:** Service names, role enums, and commit scopes in `project-docs` reflect an earlier 11-service design rather than the 7 implemented domain services and `Role` enum in `odc-server`.
- **Evidence:** Tracked in `docs/ai/architecture/DOCUMENTED_VS_ACTUAL.md`.
- **Impact:** Agents and new developers reading `project-docs` may reference non-existent services or roles.
- **Recommended Action:** Use `odc-server/docs/ai/` as backend source of truth; optionally update `project-docs` in a separate approved PR.
- **Dependencies:** Requires write approval on `SEP490-LabOdc/project-docs` if syncing upstream.

### `TD-010` — Missing GitHub branch protection & fine-grained token scoping for server-side governance enforcement
- **Category:** Security | **Severity:** Medium | **Complexity:** S | **Inputs:** `(R=3, I=3, D=1, E=1.5)` → **10.7 / P1** | **Status:** Open *(Lifecycle: `PROPOSED`)*
- **Affected Module:** Repository settings (GitHub) / `.agents/hooks/` (client-side defense-in-depth)
- **Description:** Local Antigravity hooks (`pre-edit-safety-guard.sh`, `pre-command-safety-guard.sh`, `stop-completion-gate.sh`) provide client-side enforcement, and `github-coordinator` requires `enable_write_tools: true` to invoke `gh` CLI. Because the connected GitHub OAuth token may hold broader repository write/merge scopes and shell guards cannot kernel-sandbox obfuscated scripts, server-side GitHub enforcement is required to guarantee AI/bots cannot push directly to `main`, self-approve, or merge PRs.
- **Evidence:** `docs/ai/agents/README.md` (Section 4 Enforcement Mechanisms vs. Documented Runtime Limitations); `docs/ai/decisions/ADR-0002-ai-engineering-governance-assistant.md`.
- **Impact:** Without server-side branch protection rulesets, governance-only and human-merge guarantees rely on local hooks and agent policy compliance rather than GitHub-enforced hard controls.
- **Recommended Action:** Repository owners configure GitHub branch protection / rulesets on `main` (require PR, require human approval, block force-push/direct push, require status checks once `TD-006` lands) and issue a least-privilege token for automated governance sessions (no `merge` / `admin` scopes). Optionally add a `governance` label in GitHub.
- **Dependencies:** Repository owner admin access on GitHub; complements `TD-006` (PR CI checks).

### `TD-011` — Missing baseline performance SLOs, load-testing harness & authorized non-prod benchmark environment
- **Category:** Performance | **Severity:** Medium | **Complexity:** M | **Inputs:** `(R=3, I=3, D=1, E=2.0)` → **8.0 / P1** | **Status:** Open *(Lifecycle: `PROPOSED`)*
- **Affected Module:** Repository-wide (isolated `perf-tests/`, monitoring/observability infra)
- **Description:** `odc-server` includes Spring Boot Actuator and Azure Application Insights agent `3.7.5` in Dockerfiles, but has no documented latency/throughput/error-rate SLO thresholds, no committed isolated load-testing scripts (`perf-tests/`), no Prometheus/Grafana or OpenTelemetry/Jaeger stack declared in `docker/`, and no designated authorized non-production benchmark environment with isolated mocks/sandboxes for external integrations (`PayOS`, SMTP, Firebase, S3, Gemini).
- **Evidence:** Module/config discovery in `docs/ai/architecture/PROJECT_OVERVIEW.md` and `docker/`; `docs/ai/architecture/PERFORMANCE_AND_RELIABILITY_GOVERNANCE.md`.
- **Impact:** Performance reviews must currently rely on static analysis (`Hypothesis`) rather than measured baselines (`Confirmed (measured)`), and `/workflow-performance-testing` execution must remain `Not executed` until an authorized non-prod environment is defined.
- **Recommended Action:** Define and approve target SLOs/SLAs (avg/p95/p99 latency, RPS, error rate, CPU/RAM), provision an isolated non-prod environment with sandboxed external dependencies, select fit-for-purpose load-testing tooling (e.g., `k6` as default API candidate) plus query-plan capture (`EXPLAIN ANALYZE` non-prod), and establish baseline measurements for critical flows (`api-gateway`, `user-service`, `project-service`, `payment-service`).
- **Dependencies:** Coordinates with `TD-007` (compose/deployment parity) and `TD-002` (safe non-prod env credentials).
