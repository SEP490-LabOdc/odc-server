# Skill Catalog

All skills live natively in `.agents/skills/<name>/SKILL.md` with YAML frontmatter (`name`, `description`) for Antigravity progressive disclosure. Only `name` and `description` load at startup; full instructions load strictly on demand.

## Core Engineering Skills (15)

| # | Skill | File | Purpose |
| :---: | :--- | :--- | :--- |
| 1 | `repository-analysis` | [SKILL.md](../../../.agents/skills/repository-analysis/SKILL.md) | Structural discovery of actual modules, dependencies, and doc-vs-code drift |
| 2 | `architecture-review` | [SKILL.md](../../../.agents/skills/architecture-review/SKILL.md) | Service boundaries, coupling, shared libs, and ADR alignment |
| 3 | `code-review` | [SKILL.md](../../../.agents/skills/code-review/SKILL.md) | Correctness, bugs, exceptions, maintainability, and conventions |
| 4 | `security-audit` | [SKILL.md](../../../.agents/skills/security-audit/SKILL.md) | OWASP Top 10 / API Top 10, CWE/CVE, auth/RBAC, secrets, Docker/CI |
| 5 | `performance-analysis` | [SKILL.md](../../../.agents/skills/performance-analysis/SKILL.md) | N+1, gRPC channels, outbox schedulers, Redis, WebFlux, measurement plans |
| 6 | `refactoring-planning` | [SKILL.md](../../../.agents/skills/refactoring-planning/SKILL.md) | Mandatory 8-field refactoring brief and incremental slice planning |
| 7 | `safe-refactoring` | [SKILL.md](../../../.agents/skills/safe-refactoring/SKILL.md) | Execution of approved behavior-preserving refactoring slices |
| 8 | `test-strategy` | [SKILL.md](../../../.agents/skills/test-strategy/SKILL.md) | Risk-prioritized unit/integration testing (`*Test.java` / `*IT.java`) |
| 9 | `api-contract-review` | [SKILL.md](../../../.agents/skills/api-contract-review/SKILL.md) | REST (`ApiResponse`), `api-gateway` routes, gRPC `.proto`, Kafka events |
| 10 | `database-review` | [SKILL.md](../../../.agents/skills/database-review/SKILL.md) | JPA entities, PostgreSQL schemas, indexing, `ddl-auto`, transactions |
| 11 | `dependency-analysis` | [SKILL.md](../../../.agents/skills/dependency-analysis/SKILL.md) | `odc-parent` BOM, internal coupling, third-party compatibility & CVEs |
| 12 | `technical-debt-management` | [SKILL.md](../../../.agents/skills/technical-debt-management/SKILL.md) | Debt logging, formula scoring (`P0`–`P3`), and register updates |
| 13 | `documentation-maintenance` | [SKILL.md](../../../.agents/skills/documentation-maintenance/SKILL.md) | Concise `docs/ai/`, ADR superseding, link and budget checks |
| 14 | `github-pr-review` | [SKILL.md](../../../.agents/skills/github-pr-review/SKILL.md) | `gh` CLI PR review coordinated with CodeRabbit and PR template |
| 15 | `task-planning` | [SKILL.md](../../../.agents/skills/task-planning/SKILL.md) | Dependency-ordered implementation plans for features & bug fixes |

## Workflow Skills (6)

See [WORKFLOW_CATALOG.md](../workflows/WORKFLOW_CATALOG.md) for invocation details covering:
`workflow-code-review`, `workflow-security-audit`, `workflow-performance-review`, `workflow-refactoring`, `workflow-feature-development`, `workflow-tech-debt-assessment`.
