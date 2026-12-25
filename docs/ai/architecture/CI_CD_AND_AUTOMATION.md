# CI/CD & Existing Automation Audit

> **Status:** Read-only baseline audit. No existing workflow or `.coderabbit.yaml` file was modified during AI agent setup.

## 1. Existing Automation Inventory

| File | Trigger | Current Scope | Notes |
| :--- | :--- | :--- | :--- |
| `.github/workflows/ci-cd.yml` | `push` to `main` only | Path-filters 11 services (`7` domain + `4` infra), builds & pushes Docker images to Docker Hub (injects Firebase config for `notification-service`), deploys via SSH (`appleboy/ssh-action@master`) running `docker compose -f docker-compose.api.yml pull/up -d` and `docker system prune -af` | No PR validation job; omits `shared/**`, `odc-parent/**`, `infrastructure/config-server/**`; uses older/unpinned action refs (`actions/checkout@v3`, `appleboy/ssh-action@master`) |
| `.github/workflows/manual-rebuild.yml` | `workflow_dispatch` | Builds/pushes 7 hardcoded services (`user`, `company`, `notification`, `checklist`, `email`, `api-gateway`, `eureka-server`) and deploys via SSH | Omits `project-service`, `payment-service`, `operation-service`, `file-service`, `config-server` |
| `.coderabbit.yaml` | `pull_request` (`auto_review: true`) | Enforces Build check (`mvn clean install`), Code quality (duplication, complexity, null checks), Best practices (enums/constants over hardcoded strings); `repository_access: full`, `cross_file_analysis: true` | Keep active; do not duplicate its baseline rules in manual AI reviews |

## 2. Responsibility Split: CodeRabbit vs. Antigravity (Governance Assistant)

| Concern | CodeRabbit (Automated on PR) | Antigravity Governance Assistant |
| :--- | :--- | :--- |
| Duplicate code / complex methods / null checks | Primary automated pass | Secondary / targeted when reviewing high-risk logic |
| Hardcoded strings vs. enums | Primary automated pass | Review criterion (do not repeat basic CodeRabbit noise) |
| Build check hint on PR | Automated comment | Read-only targeted Maven verification check when permitted |
| Cross-service gRPC / Kafka / API Gateway contract compatibility | Limited | **Primary** (`api-contract-review`, Architecture Reviewer) |
| OWASP / API Security / BOLA / DoS / secrets / Docker / CI review | Limited | **Primary** (`security-audit`, Security Reviewer) |
| N+1 queries / outbox concurrency / `ManagedChannel` / load testing | Limited | **Primary** (`performance-analysis`, `performance-testing`, `database-review`) |
| Requirements, task breakdown, ADRs, tech debt, progress, GitHub Issues | Not covered | **Primary** (Orchestrator + Analyst/Planner/Debt/Quality/Coordinator roles) |
| Application feature/bug/refactor implementation, PR `APPROVE`, `merge` | Not covered | **Never (human-owned)** |

## 3. Recommended Future CI Improvements (Not Implemented Yet — Requires Approval)

1. **PR Verification Workflow (`pr-ci.yml`):** Run `mvn -f odc-parent/pom.xml -B test-compile` (or changed-module tests with `-am`) on pull requests before merge.
2. **Shared-Module Triggers in `ci-cd.yml`:** Rebuild dependent services when `shared/odc-common/**`, `shared/odc-common-lib/**`, or `odc-parent/pom.xml` changes.
3. **Action Pinning & Security Hardening:** Upgrade `actions/checkout` / `docker/*` actions and pin third-party actions (especially SSH deploy action) to explicit tags or commit SHAs.
4. **Secret Scanning in CI:** Add automated secret scanning (e.g., Gitleaks) on PRs once credentials/history cleanup (`TD-002`) is addressed.
5. **Align `manual-rebuild.yml` & `docker-compose.api.yml`:** Reconcile missing services (`project`, `payment`, `operation`, `file`, `config-server`).
6. **Avoid `docker system prune -af` side effects** or scope cleanup safely during VPS deployments.

> **Do not enable** any workflow requiring new secrets, Docker Hub access, or VPS credentials without explicit repository owner approval.
