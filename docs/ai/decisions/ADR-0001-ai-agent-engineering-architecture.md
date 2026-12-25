# ADR-0001: AI Agent Engineering Architecture (Google Antigravity Native Setup)

- **Status:** Superseded by ADR-0002 (native platform layout retained; autonomous implementation operating model superseded)
- **Date:** 2026-12-25
- **Affected Modules:** Repository-wide (`AGENTS.md`, `.agents/`, `docs/ai/`, `.github/`)
- **Related Debt / Issues:** None (baseline setup)

## Context
`SEP490-LabOdc/odc-server` is a 14-module Spring Boot `3.2.0` / Java 17 microservices backend with minimal automated test coverage, active CodeRabbit PR reviews (`.coderabbit.yaml`), external planning docs (`SEP490-LabOdc/project-docs`) that have drifted from the implemented codebase, and no repository-level AI engineering governance.

Inspection of the installed Google Antigravity customization system (`/opt/antigravity/builtin/skills/agy-customizations/` and `migrate-workflows`) confirmed:
- Native customization root is `.agents/` (plus root `AGENTS.md`).
- Rule files are capped at `24,000` bytes each with a `20,000`-token aggregate rules budget.
- Legacy `.agents/workflows/*.md` / `.agent/workflows/*.md` files are **deprecated**; workflows are implemented natively as Skills (`.agents/skills/<name>/SKILL.md`), which support slash-command invocation and progressive disclosure.
- Lifecycle hooks are supported via `.agents/hooks.json` (`type: "command"`, strict protojson camelCase I/O).
- Specialist subagents are supported at runtime via `define_subagent` / `invoke_subagent`, with no static auto-loaded `.agents/subagents/` manifest.

## Problem
Establish a maintainable, token-efficient, safe AI agent engineering infrastructure that supports reviews, audits, refactoring, feature development, testing, docs, and PR workflows without duplicating config trees, inventing unsupported Antigravity files, or modifying application code during setup.

## Considered Alternatives
1. **Option A — Duplicate `.agent/` + `.agents/` layout with legacy markdown workflows:** Mirrors older templates, but introduces duplication and uses deprecated workflow files.
2. **Option B — Native `.agents/` layout + Skills-based workflows + runtime subagent specs in `docs/ai/agents/` + `.agents/hooks.json`:** Matches current Antigravity capabilities, avoids duplication, enables progressive disclosure and native slash commands, and stays portable for developers.
3. **Option C — Documentation-only proposal (`docs/ai/` without `.agents/`):** Low risk, but fails to provide operational discovery, hooks, or slash-invocable workflows.

## Decision
Adopt **Option B**:
1. Place root Orchestrator governance in `AGENTS.md` (strictly `< 24,000` bytes) and modular topic rules in `.agents/rules/*.md`.
2. Implement all 15 core engineering skills and all 6 reusable workflows (`workflow-*`) natively in `.agents/skills/<name>/SKILL.md`. Do not create a duplicate `.agent/` directory.
3. Store persistent knowledge, ADRs, tech debt register, roadmap, and reusable specialist agent specs (`define_subagent` prompts) in `docs/ai/`.
4. Implement lightweight, deterministic lifecycle hooks in `.agents/hooks.json` + `.agents/hooks/` (`SessionStart`, `PreToolUse`, `Stop`) plus local validation scripts in `.agents/scripts/`.
5. Use `.github/pull_request_template.md` (GitHub's recognized filename) and structured YAML forms in `.github/ISSUE_TEMPLATE/`, leaving `.github/workflows/*` and `.coderabbit.yaml` untouched.
6. Support both runtime specialist subagents and honest sequential Orchestrator role passes.

## Rationale
Aligns strictly with verified Antigravity runtime support, minimizes context overhead via progressive disclosure, prevents conflicting edits through single-writer orchestration, and preserves all existing application code and CI automation untouched.

## Trade-offs
- Specialist agent definitions in `docs/ai/agents/` are not auto-discovered as static YAML/JSON agents; the Orchestrator reads and passes them to `define_subagent` (or executes them sequentially).
- Native hooks run synchronously (`type: "command"`), so hook scripts must stay lightweight and avoid expensive Maven builds on every edit.
- Pre-existing CodeRabbit automation remains separate; agents must consciously avoid repeating basic style/enum checks.

## Consequences
- **Positive:** Immediate slash-command workflows, automated secret/destructive-action safety gates, grounded persistent knowledge distinguishing documented vs. actual architecture, and reproducible validation via `./.agents/scripts/validate-architecture.sh`.
- **Negative / Costs:** Developers must keep `docs/ai/architecture/` and `TECH_DEBT_REGISTER.md` updated as services evolve.
- **Follow-up Actions:** Periodically run `./.agents/scripts/validate-architecture.sh`; schedule prioritized technical debt items (`TD-001`–`TD-009`) only after explicit team approval.
