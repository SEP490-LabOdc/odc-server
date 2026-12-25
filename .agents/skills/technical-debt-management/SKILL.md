---
name: technical-debt-management
description: >-
  Logs, classifies, scores, prioritizes, and updates technical debt entries and the phased
  refactoring roadmap in docs/ai/technical-debt/. Use when capturing deferred issues, running
  debt assessments, or closing verified debt items.
---

# Technical Debt Management

## Purpose
Maintain a single, transparent, evidence-based technical debt backlog so deferred issues are tracked systematically rather than fixed ad-hoc inside unrelated PRs.

## Activation Conditions
- Discovering systemic debt during a review, audit, or feature task that is out of scope to fix immediately.
- Running periodic debt assessments (`/workflow-tech-debt-assessment`).
- Updating debt statuses after an approved remediation PR is verified.

## Negative Activation Conditions
- Do NOT activate to silently execute debt fixes during an unrelated task or log minor cosmetic preferences as debt items.

## Required Context
- `docs/ai/technical-debt/README.md` (categories, priority formula, status lifecycle)
- `docs/ai/technical-debt/TECH_DEBT_REGISTER.md`
- `docs/ai/technical-debt/REFACTORING_ROADMAP.md`

## Execution Procedure
1. Check `TECH_DEBT_REGISTER.md` to avoid duplicating an existing `TD-NNN` entry.
2. Verify every claim against actual repository evidence (file paths, line/config keys — **zero secret literals**).
3. Assign Category, Severity, Complexity (`S`/`M`/`L`/`XL`), Dependencies, and compute `Priority Score = (R*3 + I*2 + D) / E` (`P0`–`P3`).
4. Populate all 11 required fields (Unique ID, Category, Affected module, Description, Evidence, Severity, Impact, Recommended action, Estimated complexity, Dependencies, Status).
5. Update the summary table in `TECH_DEBT_REGISTER.md` and link into `REFACTORING_ROADMAP.md` if it affects sequencing.
6. Only mark an item `Closed` after a verified fix exists.

## Expected Output
- Updated/proposed `TD-NNN` entries, priority rationale, and roadmap placement (if applicable).

## Validation Checklist
- [ ] All 11 required fields present on every entry.
- [ ] Zero secret/credential values recorded.
- [ ] Priority score computed transparently using `docs/ai/technical-debt/README.md`.

## Stop Conditions
- Do NOT modify application code when running debt triage; route approved remediation through `/workflow-refactoring`.

## Related Skills
- `repository-analysis`, `refactoring-planning`, `documentation-maintenance`, `architecture-review`
