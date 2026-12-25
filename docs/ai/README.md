# LabOdc Server — AI Engineering Governance Assistant

Master index for the governance-only AI engineering architecture in `SEP490-LabOdc/odc-server`, built natively for **Google Antigravity** (see [ADR-0002](decisions/ADR-0002-ai-engineering-governance-assistant.md)).

> **Operating principle:** *"AI manages engineering work and evaluates engineering quality. Humans own and implement the software."*
> *"AI measures, analyzes, tests, and governs performance. Humans implement performance improvements."*

## Directory Map

| Location | Purpose |
| :--- | :--- |
| [AGENTS.md](../../AGENTS.md) | Root Engineering Orchestrator governance, MAY/MUST NOT boundary, rule precedence, task routing |
| [.agents/rules/](../../.agents/rules/) | 9 modular governance rules (incl. `governance-boundaries`, `security`, `performance`, `testing`, `refactoring-safety`, `git-and-pr`) |
| [.agents/skills/](../../.agents/skills/) | 18 core governance skills + 9 workflow skills (`workflow-*`, invocable via `/workflow-<name>`) |
| [.agents/hooks.json](../../.agents/hooks.json) | Lifecycle guard hooks (`SessionStart`, `PreToolUse`, `Stop`) enforcing governance write allowlist & Git/GitHub blocks |
| [.agents/scripts/](../../.agents/scripts/) | Local deterministic checks: `secret-scan.sh`, `targeted-maven-check.sh`, `validate-architecture.sh` |
| [architecture/](architecture/) | Verified topology, drift audit, invariants, CI/CD split, quality gates, [GitHub Governance Policy](architecture/GITHUB_GOVERNANCE_AND_REVIEW_POLICY.md), [Performance & Reliability Governance](architecture/PERFORMANCE_AND_RELIABILITY_GOVERNANCE.md) |
| [agents/](agents/) | 11 governance roles, migration map, responsibility matrix, permission matrix & honest runtime limitations |
| [context/](context/) | Progressive context engineering guide, knowledge lifecycle, handoff template, finding schema |
| [decisions/](decisions/) | Architecture Decision Records (`ADR-0001` superseded by `ADR-0002`) |
| [technical-debt/](technical-debt/) | Prioritized technical debt register (`TD-001`–`TD-011`) and human-executed refactoring roadmap |
| [workflows/](workflows/) | Catalog of 9 governance workflows and invocation guide |
| [guides/](guides/) | Skill catalog, maintenance guide, and refactoring proposal preparation guide |
| [.github/](../../.github/) | PR template (`pull_request_template.md`) and 6 structured YAML issue forms (`ISSUE_TEMPLATE/`) |

## Quick Start for Humans & Agents

1. **Start any session** with [AGENTS.md](../../AGENTS.md) and `.agents/hooks/` active.
2. **Consult verified architecture** in [PROJECT_OVERVIEW.md](architecture/PROJECT_OVERVIEW.md) and [DOCUMENTED_VS_ACTUAL.md](architecture/DOCUMENTED_VS_ACTUAL.md).
3. **Load minimal context** using [CONTEXT_ENGINEERING_GUIDE.md](context/CONTEXT_ENGINEERING_GUIDE.md).
4. **Invoke a governance workflow:** `/workflow-requirement-analysis`, `/workflow-task-planning`, `/workflow-code-review`, `/workflow-security-audit`, `/workflow-architecture-review`, `/workflow-technical-debt`, `/workflow-progress-review`, `/workflow-performance-review`, `/workflow-performance-testing`.
5. **Validate governance health:**
   ```bash
   ./.agents/scripts/validate-architecture.sh
   ./.agents/scripts/secret-scan.sh --changed
   ```

## Task Lifecycle
`PROPOSED` → `DISCUSSION` → `ACCEPTED` → `IMPLEMENTED` *(human only)* → `VERIFIED` *(AI verifies evidence / retests)*.
