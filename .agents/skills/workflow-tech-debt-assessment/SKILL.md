---
name: workflow-tech-debt-assessment
description: >-
  Executes Workflow F (8-step Technical Debt Assessment) to inspect scoped modules, classify and
  prioritize debt using the transparent formula, and produce backlog items in TECH_DEBT_REGISTER.md.
  Invoke with /workflow-tech-debt-assessment.
---

# Workflow F: Technical Debt Assessment

## Purpose
Systematically discover, classify, score, and prioritize technical debt across `odc-server` (or specific modules) without modifying application code.

## Invocation
- Slash command: `/workflow-tech-debt-assessment`
- Natural language: "Assess technical debt in `project-service` / update the debt backlog."

## Activation & Negative Conditions
- **Use when:** Auditing a module/repo for maintainability, architecture, reliability, testing, security, perf, infra, or doc debt.
- **Do not use when:** Executing debt fixes (use `/workflow-refactoring` after approval).

## Specialist Routing
- Primary: **Architecture Agent** (`docs/ai/agents/architecture-agent.md`), **Code Review Agent** (`docs/ai/agents/code-review-agent.md`), **Documentation Agent** (`docs/ai/agents/documentation-agent.md`)
- Conditional (see `docs/ai/agents/README.md`): **Security Agent**, **Performance Agent**, **Testing Agent**, **DevOps Agent** (match scoped debt categories)

## Step-by-Step Procedure
1. **Inspect relevant code:** Scope to target modules/files via `repository-analysis` (avoid blind full-repo scans unless explicitly requested).
2. **Identify technical debt:** Collect concrete evidence (file paths, line/key refs, code smells, missing tests, config drift — **zero secret values**).
3. **Classify findings:** Assign one of the 8 categories (`Architecture`, `Security`, `Performance`, `Maintainability`, `Reliability`, `Testing`, `Infrastructure`, `Documentation`) and `Confirmed` vs. `Hypothesis`.
4. **Assess impact:** Document concrete business/reliability/security/velocity impact.
5. **Estimate complexity:** Rate `S` / `M` / `L` / `XL`.
6. **Identify dependencies:** Note prerequisite items (e.g., `TD-001` tests before `TD-005` consolidation).
7. **Prioritize improvements:** Score using `(R*3 + I*2 + D) / E` (`docs/ai/technical-debt/README.md`) to assign `P0`–`P3`.
8. **Produce actionable backlog items:** Format all 11 required fields per entry and propose updates to `TECH_DEBT_REGISTER.md` and `REFACTORING_ROADMAP.md`.

## Quality Gate & Expected Output
All entries follow `docs/ai/technical-debt/README.md` with zero duplicates against existing `TD-NNN` IDs and zero exposed secrets.

## Stop Conditions
- Do NOT modify application code during debt assessment. Obtain approval before removing/downgrading existing P0/P1 items.

## Related Skills
- `technical-debt-management`, `repository-analysis`, `architecture-review`, `code-review`, `refactoring-planning`
