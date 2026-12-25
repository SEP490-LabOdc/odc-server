# Workflow Catalog & Invocation Guide

> **Antigravity Platform Note:** Legacy `.agents/workflows/*.md` / `.agent/workflows/*.md` files are **deprecated** in this version of Google Antigravity (confirmed via the built-in `migrate-workflows` skill). All 6 workflows are implemented natively as Skills under `.agents/skills/workflow-*/SKILL.md`, giving them first-class slash-command invocation (`/<name>`), semantic auto-discovery, and progressive context disclosure.

## Catalog

| Workflow | Skill Path | Slash Command | Steps | Primary Specialists | Typical Use |
| :--- | :--- | :--- | :---: | :--- | :--- |
| **A: Code Review** | [workflow-code-review](../../../.agents/skills/workflow-code-review/SKILL.md) | `/workflow-code-review` | 9 | Code Review (+ Security/Perf/Arch if triggered) | Reviewing diffs, modules, or PRs |
| **B: Security Audit** | [workflow-security-audit](../../../.agents/skills/workflow-security-audit/SKILL.md) | `/workflow-security-audit` | 9 | Security (+ DevOps/Arch) | Auth/RBAC, webhooks, secrets, Docker/CI audit |
| **C: Performance Review** | [workflow-performance-review](../../../.agents/skills/workflow-performance-review/SKILL.md) | `/workflow-performance-review` | 8 | Performance (+ Arch/Security) | N+1, gRPC channels, outbox schedulers, WebFlux |
| **D: Refactoring** | [workflow-refactoring](../../../.agents/skills/workflow-refactoring/SKILL.md) | `/workflow-refactoring` | 11 | Arch, Refactoring, Testing, Code Review, Docs | Approved incremental debt remediation |
| **E: Feature Development** | [workflow-feature-development](../../../.agents/skills/workflow-feature-development/SKILL.md) | `/workflow-feature-development` | 10 | Orchestrator, Testing (+ conditional specialists) | Features & functional bug fixes |
| **F: Tech Debt Assessment** | [workflow-tech-debt-assessment](../../../.agents/skills/workflow-tech-debt-assessment/SKILL.md) | `/workflow-tech-debt-assessment` | 8 | Arch, Code Review, Docs (+ domain specialists) | Backlog triage & roadmap updates |

## How to Invoke

1. **Explicit slash command:** Type `/workflow-code-review` (or any command above) followed by your target module, diff, or issue ID.
2. **Natural language:** Ask e.g. *"Run a security audit on `api-gateway`"* — Antigravity reads each skill's YAML `description` and activates the matching workflow skill on demand.
3. **Sequential vs. Parallel:** The Orchestrator may run independent read-only specialist checks in parallel via `define_subagent`/`invoke_subagent` (using prompts in `docs/ai/agents/`) or run them sequentially and report that honestly.

## Shared Output Standards
- Findings format: [FINDING_SCHEMA.md](../context/FINDING_SCHEMA.md)
- Handoff format: [HANDOFF_TEMPLATE.md](../context/HANDOFF_TEMPLATE.md)
- Completion gates: [QUALITY_GATES_AND_DOD.md](../architecture/QUALITY_GATES_AND_DOD.md)
