# Skill Catalog

All skills live natively in `.agents/skills/<name>/SKILL.md` with YAML frontmatter (`name`, `description`) for Antigravity progressive disclosure. Only `name` and `description` load at startup; full instructions load strictly on demand.

## Core Governance Skills (18)

| # | Skill | File | Purpose |
| :---: | :--- | :--- | :--- |
| 1 | `repository-analysis` | [SKILL.md](../../../.agents/skills/repository-analysis/SKILL.md) | Read-only structural discovery of actual modules, dependencies, and drift |
| 2 | `requirement-analysis` | [SKILL.md](../../../.agents/skills/requirement-analysis/SKILL.md) | Ambiguity detection, `Role`/contract mapping, testable acceptance criteria |
| 3 | `architecture-review` | [SKILL.md](../../../.agents/skills/architecture-review/SKILL.md) | Service boundaries, coupling, scalability, shared libs, and `Proposed` ADRs |
| 4 | `code-review` | [SKILL.md](../../../.agents/skills/code-review/SKILL.md) | Correctness, bugs, perf regressions, exceptions, conventions (no `APPROVE`) |
| 5 | `security-audit` | [SKILL.md](../../../.agents/skills/security-audit/SKILL.md) | OWASP Top 10 / API Top 10, DoS/resource exhaustion, CWE/CVE, secrets, infra |
| 6 | `performance-analysis` | [SKILL.md](../../../.agents/skills/performance-analysis/SKILL.md) | Static N+1, gRPC channels, outbox schedulers, Redis, WebFlux, SLO handoff |
| 7 | `performance-testing` | [SKILL.md](../../../.agents/skills/performance-testing/SKILL.md) | 6-type empirical testing governance, safety gate, tools, 18-field report |
| 8 | `database-review` | [SKILL.md](../../../.agents/skills/database-review/SKILL.md) | JPA entities, schemas, indexing, `EXPLAIN`/`EXPLAIN ANALYZE`, transactions |
| 9 | `api-contract-review` | [SKILL.md](../../../.agents/skills/api-contract-review/SKILL.md) | REST (`ApiResponse`), `api-gateway` routes, gRPC `.proto`, Kafka schemas |
| 10 | `dependency-analysis` | [SKILL.md](../../../.agents/skills/dependency-analysis/SKILL.md) | `odc-parent` BOM, coupling, third-party compatibility & verified CVEs |
| 11 | `task-planning` | [SKILL.md](../../../.agents/skills/task-planning/SKILL.md) | Dependency-ordered task breakdown and prioritization for human engineers |
| 12 | `refactoring-planning` | [SKILL.md](../../../.agents/skills/refactoring-planning/SKILL.md) | Mandatory 8-field refactoring proposal brief (human-executed) |
| 13 | `test-strategy` | [SKILL.md](../../../.agents/skills/test-strategy/SKILL.md) | Test-gap assessment, expectation specs & evidence review (no `src/test/**` edits) |
| 14 | `technical-debt-management` | [SKILL.md](../../../.agents/skills/technical-debt-management/SKILL.md) | Debt scoring (`P0`–`P3`), recurring perf debt, register & issue linkage |
| 15 | `progress-tracking` | [SKILL.md](../../../.agents/skills/progress-tracking/SKILL.md) | Lifecycle status (`PROPOSED`–`VERIFIED`), blockers, evidence, next tasks |
| 16 | `github-pr-review` | [SKILL.md](../../../.agents/skills/github-pr-review/SKILL.md) | PR diff review with `COMMENT`/`REQUEST_CHANGES` only & follow-up issues |
| 17 | `github-governance-publishing` | [SKILL.md](../../../.agents/skills/github-governance-publishing/SKILL.md) | Deduplicated 10-field Issues, comments, reviews, labeled governance-only PRs |
| 18 | `documentation-maintenance` | [SKILL.md](../../../.agents/skills/documentation-maintenance/SKILL.md) | Concise governance docs, ADR superseding, budget & link validation |

## Workflow Skills (9)

See [WORKFLOW_CATALOG.md](../workflows/WORKFLOW_CATALOG.md) for invocation details covering:
`workflow-requirement-analysis`, `workflow-task-planning`, `workflow-code-review`, `workflow-security-audit`, `workflow-architecture-review`, `workflow-technical-debt`, `workflow-progress-review`, `workflow-performance-review`, `workflow-performance-testing`.

*(Retired implementation skill `safe-refactoring` and workflows `workflow-feature-development`, `workflow-refactoring`, `workflow-tech-debt-assessment` were removed in `ADR-0002`.)*
