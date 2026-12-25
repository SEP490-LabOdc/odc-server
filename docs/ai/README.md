# LabOdc Server — AI Agent Engineering Architecture

Master index for the repository-level AI-assisted engineering architecture in `SEP490-LabOdc/odc-server`, built natively for **Google Antigravity**.

> **Status:** Setup complete (documentation, governance, skills, workflows, hooks, and GitHub templates). No application code, API contracts, database schemas, or deployment workflows have been modified.

## Directory Map

| Location | Purpose |
| :--- | :--- |
| [AGENTS.md](../../AGENTS.md) | Root Antigravity Orchestrator configuration, rule precedence, 15 mandatory rules, task routing |
| [.agents/rules/](../../.agents/rules/) | Modular governance rules (architecture, coding conventions, security, performance, testing, refactoring safety, git/PR, context) |
| [.agents/skills/](../../.agents/skills/) | 15 core engineering skills + 6 workflow skills (`workflow-*`, invocable via `/workflow-<name>`) |
| [.agents/hooks.json](../../.agents/hooks.json) | Native Antigravity lifecycle hooks (`SessionStart`, `PreToolUse`, `Stop`) pointing to `.agents/hooks/` |
| [.agents/scripts/](../../.agents/scripts/) | Local deterministic helpers: `secret-scan.sh`, `targeted-maven-check.sh`, `validate-architecture.sh` |
| [architecture/](architecture/) | Persistent, verified system knowledge, documented-vs-actual drift, invariants, CI/CD audit, quality gates |
| [agents/](agents/) | Orchestrator + 8 specialist agent role specs and runtime `define_subagent` prompts |
| [context/](context/) | Progressive context engineering guide, knowledge lifecycle, handoff template, finding schema |
| [decisions/](decisions/) | Architecture Decision Records (ADRs) and governance process |
| [technical-debt/](technical-debt/) | Prioritized technical debt register (`TD-001`–`TD-009`) and future refactoring roadmap |
| [workflows/](workflows/) | Workflow catalog and invocation instructions |
| [guides/](guides/) | Skill catalog, maintenance guide, and future refactoring preparation guide |
| [.github/](../../.github/) | PR template (`pull_request_template.md`) and 6 structured YAML issue forms (`ISSUE_TEMPLATE/`) |

## Quick Start for Humans & Agents

1. **Start any task** by letting Antigravity read [AGENTS.md](../../AGENTS.md) automatically.
2. **Consult verified architecture** in [PROJECT_OVERVIEW.md](architecture/PROJECT_OVERVIEW.md) and [DOCUMENTED_VS_ACTUAL.md](architecture/DOCUMENTED_VS_ACTUAL.md).
3. **Load minimal context** using [CONTEXT_ENGINEERING_GUIDE.md](context/CONTEXT_ENGINEERING_GUIDE.md) instead of scanning all 14 modules.
4. **Invoke a workflow** via slash command (`/workflow-code-review`, `/workflow-security-audit`, `/workflow-performance-review`, `/workflow-refactoring`, `/workflow-feature-development`, `/workflow-tech-debt-assessment`) or natural language.
5. **Validate infrastructure health** anytime with:
   ```bash
   ./.agents/scripts/validate-architecture.sh
   ```

## Documented vs. Implemented Platform Notes

- **Workflows:** Legacy `.agents/workflows/*.md` / `.agent/workflows/*.md` files are deprecated in this Antigravity build; workflows are implemented natively as Skills under `.agents/skills/workflow-*/SKILL.md`.
- **Subagents:** Static `.agents/subagents/` auto-discovery is not built in; reusable specialist definitions live in [agents/](agents/) and can be instantiated at runtime via `define_subagent`/`invoke_subagent` or executed sequentially with honest reporting.
- **No duplicate `.agent/` directory:** All native customizations live strictly under `.agents/`.
