---
name: technical-debt-management
description: >-
  Logs, classifies, scores, prioritizes, and tracks technical debt (including recurring performance
  bottlenecks) in docs/ai/technical-debt/ and links entries to GitHub Issues across the
  PROPOSED-to-VERIFIED lifecycle.
---

# Technical Debt Management

## Purpose
Maintain a single, transparent, evidence-based technical debt backlog so deferred issues and recurring performance bottlenecks are tracked systematically for human remediation — never fixed ad-hoc or silently by AI.

## Activation Conditions
- Discovering systemic debt or recurring performance bottlenecks during a review, audit, or performance test.
- Running periodic debt assessments (`/workflow-technical-debt`).
- Updating debt statuses after verifying human-implemented remediation evidence.

## Negative Activation Conditions
- Do NOT activate to modify application code or execute debt fixes directly.
- Do NOT log minor cosmetic preferences or duplicate existing `TD-NNN` entries / GitHub Issues.

## Required Context
- `docs/ai/technical-debt/README.md` (8 categories, priority formula, lifecycle)
- `docs/ai/technical-debt/TECH_DEBT_REGISTER.md` and `REFACTORING_ROADMAP.md`
- Open/closed GitHub Issues (to avoid duplicates)

## Execution Procedure
1. Check `TECH_DEBT_REGISTER.md` and GitHub Issues to avoid duplicating existing `TD-NNN` items.
2. Verify every claim against actual repository or measurement evidence (**zero secret literals**).
3. Assign Category (`Architecture`, `Security`, `Performance`, `Maintainability`, `Reliability`, `Testing`, `Infrastructure`, `Documentation`), Severity, Complexity (`S`/`M`/`L`/`XL`), Dependencies, and compute `Priority Score = (R*3 + I*2 + D) / E` (`P0`–`P3`).
4. Populate all 11 required register fields and map lifecycle status (`PROPOSED → DISCUSSION → ACCEPTED → IMPLEMENTED → VERIFIED`).
5. Update `TECH_DEBT_REGISTER.md`, link into `REFACTORING_ROADMAP.md` if sequencing shifts, and draft/publish 10-field GitHub Issues via `github-governance-publishing`.
6. Only advance an item to `VERIFIED` / `Closed` after concrete human-implementation verification evidence exists.

## Expected Output
- Updated/proposed `TD-NNN` entries, priority rationale, roadmap placement, lifecycle status, and GitHub Issue references.

## Validation Checklist
- [ ] All 11 required fields present on every entry.
- [ ] Zero secret/credential values recorded.
- [ ] Priority score computed transparently using `docs/ai/technical-debt/README.md`.
- [ ] Recurring performance bottlenecks linked to `performance-testing` findings where measured.

## Stop Conditions
- Do NOT modify application code or downgrade/remove existing `P0`/`P1` items without human agreement. Route proposals through `/workflow-task-planning` (`refactoring-planning`).

## Related Skills
- `repository-analysis`, `refactoring-planning`, `performance-testing`, `github-governance-publishing`, `workflow-technical-debt`
