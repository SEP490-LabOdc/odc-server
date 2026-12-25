---
name: workflow-progress-review
description: >-
  Executes the Progress Review governance workflow (Open Issues -> Task Status -> Blockers ->
  Verification Evidence -> Recommended Next Tasks). Invoke with /workflow-progress-review.
---

# Workflow: Progress Review

## Purpose
Assess open engineering work, track lifecycle status, surface blockers and missing evidence (including performance remediation tasks), and recommend the next highest-value tasks for human engineers.

## Invocation
- Slash command: `/workflow-progress-review`
- Natural language: "Review open issues / sprint progress / blockers / recommend next tasks."

## Activation & Negative Conditions
- **Use when:** Reviewing backlog health, tracking PR/issue progress, auditing verification evidence before `VERIFIED`, or prioritizing next work.
- **Do not use when:** Asked to implement blocked tasks directly, close unverified issues, or merge PRs.

## Lifecycle Alignment
Audits items across **`PROPOSED → DISCUSSION → ACCEPTED → IMPLEMENTED → VERIFIED`**, enforcing evidence gates before advancing to **`VERIFIED`**.

## Specialist Routing
- Primary: **Engineering Orchestrator** (`docs/ai/agents/orchestrator.md`), **Quality Reviewer** (`docs/ai/agents/quality-reviewer.md`), **Technical Debt Manager** (`docs/ai/agents/technical-debt-manager.md`)
- Conditional: **Performance Reviewer** (verifying perf remediation retests)
- Publishing: **GitHub Coordinator** (`docs/ai/agents/github-coordinator.md`)

## Step-by-Step Procedure
1. **Open issues & PRs:** Fetch current open issues and PRs (bounded `gh` queries) plus local `TECH_DEBT_REGISTER.md` / `REFACTORING_ROADMAP.md`.
2. **Task status mapping:** Map every item to `PROPOSED`, `DISCUSSION`, `ACCEPTED`, `IMPLEMENTED`, or `VERIFIED`.
3. **Blockers:** Identify unresolved decisions, missing prerequisites (`TD-001`, `TD-002`, `TD-011`), unapproved ADRs, and stalled `P0`/`P1` items or performance remediations.
4. **Verification evidence:** Audit claimed test/build/security/performance evidence honestly (`Passed` / `Failed` / `Not executed` / `Not applicable`); flag missing evidence.
5. **Recommended next tasks:** Output a prioritized next-task list with rationale, dependencies, human vs. AI governance actions, and optional status comments on GitHub Issues (`github-governance-publishing`).

## Quality Gate & Expected Output
Satisfy **Progress Review** gate in `docs/ai/architecture/QUALITY_GATES_AND_DOD.md`. Output lifecycle status table, blocker list, evidence-gap report, and recommended next tasks.

## Stop Conditions
- Never mark items `VERIFIED` without verified evidence, close unverified issues, or merge PRs.

## Related Skills
- `progress-tracking`, `technical-debt-management`, `test-strategy`, `github-governance-publishing`
