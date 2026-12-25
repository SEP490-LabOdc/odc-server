---
name: workflow-technical-debt
description: >-
  Executes the Technical Debt governance workflow (Debt Discovery -> Classification ->
  Prioritization -> GitHub Issues -> Roadmap Update). Invoke with /workflow-technical-debt.
---

# Workflow: Technical Debt

## Purpose
Systematically discover, classify, score, and prioritize technical debt (including recurring performance bottlenecks), publish deduplicated GitHub Issues, and keep `TECH_DEBT_REGISTER.md` and `REFACTORING_ROADMAP.md` aligned — without modifying application code.

## Invocation
- Slash command: `/workflow-technical-debt`
- Natural language: "Assess technical debt in `project-service` / triage backlog / update roadmap."

## Activation & Negative Conditions
- **Use when:** Discovering/auditing debt, tracking recurring perf bottlenecks, scoring priorities, or refreshing the roadmap.
- **Do not use when:** Asked to execute debt fixes directly (humans implement; route task breakdown through `/workflow-task-planning`).

## Lifecycle Alignment
Tracks debt items across **`PROPOSED → DISCUSSION → ACCEPTED → IMPLEMENTED → VERIFIED`** (human remediation required before `VERIFIED`).

## Specialist Routing
- Primary: **Technical Debt Manager** (`docs/ai/agents/technical-debt-manager.md`)
- Conditional: **Architecture Reviewer**, **Code Reviewer**, **Security Reviewer**, **Performance Reviewer**, **Quality Reviewer** (match scoped debt categories)
- Publishing: **GitHub Coordinator** (`docs/ai/agents/github-coordinator.md`)

## Step-by-Step Procedure
1. **Debt discovery:** Inspect scoped modules/configs/perf reports (`repository-analysis`) and gather concrete file/line/metric evidence (**zero secret literals**).
2. **Classification:** Assign one of the 8 categories (`Architecture`, `Security`, `Performance`, `Maintainability`, `Reliability`, `Testing`, `Infrastructure`, `Documentation`), Severity, Complexity (`S`/`M`/`L`/`XL`), and `Confirmed` vs. `Hypothesis`.
3. **Prioritization:** Compute `Priority Score = (R*3 + I*2 + D) / E` (`docs/ai/technical-debt/README.md`) into `P0`–`P3`, capturing dependencies and recurring perf impact.
4. **GitHub Issues:** Deduplicate against `TECH_DEBT_REGISTER.md` and open+closed GitHub Issues; publish 10-field `tech-debt` issues (`github-governance-publishing`).
5. **Roadmap update:** Update `docs/ai/technical-debt/TECH_DEBT_REGISTER.md` (all 11 fields) and `REFACTORING_ROADMAP.md` via governance-only PR if changed.

## Quality Gate & Expected Output
Satisfy **Technical Debt** and **GitHub Issue Publishing (5-point)** gates in `docs/ai/architecture/QUALITY_GATES_AND_DOD.md`. Return debt table, priority scores, roadmap updates, and published GitHub Issue URLs.

## Stop Conditions
- Do NOT modify application code, close debt without verified evidence, or downgrade `P0`/`P1` items without human agreement.

## Related Skills
- `technical-debt-management`, `repository-analysis`, `refactoring-planning`, `performance-testing`, `github-governance-publishing`
