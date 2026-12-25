# Documented vs. Actual vs. Proposed Architecture

> **Purpose:** Prevent agents from assuming `SEP490-LabOdc/project-docs` reflects the current `odc-server` codebase. Always treat the **Actual Implemented** column as ground truth unless a task explicitly asks to align toward a proposed target.

| Area | Documented (`SEP490-LabOdc/project-docs`) | Actual Implemented (`odc-server`) | Proposed Future Direction |
| :--- | :--- | :--- | :--- |
| Domain services | 11+ planned services (`user`, `talent-pool`, `business`, `contract`, `odc-team`, `project`, `notification`, `analytics`, `skill-matching`, `marketplace`, `learning`) | 7 domain services (`user`, `company`, `checklist`, `project`, `notification`, `payment`, `operation`) | Keep the 7 implemented services as baseline; only split/add services when justified by an ADR |
| Infrastructure services | `api-gateway`, `eureka-server`, `config-server` | `api-gateway`, `eureka-server`, `config-server` (no Dockerfile), `email-service`, `file-service` | Add `config-server` containerization only if centralized config is actively used in prod |
| Role taxonomy | `ROLE_ADMIN`, `ROLE_BUSINESS_DIRECTOR`, `ROLE_BUSINESS_MANAGER`, `ROLE_PROJECT_MANAGER`, `ROLE_SENIOR_TALENT`, `ROLE_TALENT`, `ROLE_USER`, `ROLE_BUSINESS_CLIENT`, `ROLE_CLIENT_PROJECT_MANAGER` | `com.odc.common.constant.Role`: `SYSTEM_ADMIN`, `LAB_ADMIN`, `SUPERVISOR`, `USER`, `COMPANY`, `MENTOR`, `TALENT`, `SYSTEM` | Use `com.odc.common.constant.Role` in all code and security checks; reconcile `project-docs` separately if desired |
| API Gateway routes | Matches planned services including `business-service` and `talent-pool-service` | Routes cover all 9 HTTP services **plus stale routes** for `business-service` and `talent-pool-service` | Remove stale routes after confirming no external client dependency (`TD-003`) |
| Shared library Maven coordinates | Referenced generically as `shared-lib` | `odc-parent/pom.xml` `<dependencyManagement>` declares `com.labodc:{odc-common,odc-common-lib}`, while actual modules inherit `com.odc` | Align coordinates carefully in a dedicated build cleanup PR (`TD-008`) |
| Maven profiles | `odc-parent/README.md` documents `dev`, `test`, `prod`, `docker` profiles | No `<profiles>` section exists in `odc-parent/pom.xml` | Update README or add actual profiles via approved build change (`TD-008`) |
| Docker Compose coverage | Full platform deployment | `docker/docker-compose.api.yml` lists only 6 services (missing `project-service`, `payment-service`, `operation-service`, `email-service`, `file-service`, `config-server`) | Reconcile compose files with production VPS deployment before relying on local compose (`TD-007`) |
| CI/CD & manual rebuild | Full automated build, test, and deploy | `ci-cd.yml` runs only on `push` to `main`, has no PR build/test job, misses `shared/**`/`odc-parent/**`/`config-server/**` filters; `manual-rebuild.yml` lists only 7 services | Add PR build/test CI and align service matrices after approval (`TD-006`) |
| Database schema management | ERD / schema docs in `project-docs/generated-docs/` | All 8 DB-backed services default to Hibernate `ddl-auto: ${JPA_DDL_AUTO:update}` with no Flyway/Liquibase | Introduce versioned migrations (Flyway or Liquibase) incrementally with `validate` in prod (`TD-004`) |
| Commit scopes | Lists planned services (`talent-pool-service`, `business-service`, etc.) | Actual modules are listed in `.agents/rules/git-and-pr.md` | Use actual `odc-server` module names as commit scopes |
| AI agent platform | `.trae/` rules in `project-docs` | Native Google Antigravity **AI Engineering Governance Assistant** (`AGENTS.md`, `.agents/`, `docs/ai/`; governance-only per `ADR-0002`) | Maintain governance-only model; add server-side branch protection & token scoping (`TD-010`) |

## Verification Rule for Agents

When starting a task that cites a service, role, endpoint, or profile from `project-docs`:
1. Verify it exists in `odc-server` before designing or editing.
2. Flag any mismatch explicitly rather than creating stub services, renamed roles, or speculative abstractions.
