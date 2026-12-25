---
name: progress-tracking
description: >-
  Reviews open GitHub Issues, PRs, technical debt, and performance remediation items in odc-server
  to assess lifecycle status (PROPOSED to VERIFIED), blockers, verification evidence, and recommended
  next engineering tasks without implementing code.
---

# Progress Tracking

## Purpose
Maintain clear visibility into engineering execution status, stale blockers, verification gaps, and prioritized next tasks across `odc-server` governance artifacts.

## Activation Conditions
- Assessing open issues, active PRs, sprint progress, or technical debt burn-down.
- Verifying whether human-implemented tasks have sufficient evidence to move from `IMPLEMENTED` to `VERIFIED`.
- Recommending the highest-value next engineering tasks.

## Negative Activation Conditions
- Do NOT activate to modify application source code, close issues without verified evidence, or merge/approve PRs.

## Required Context
- Open/closed issues and PRs (`gh issue list`, `gh pr list` on `SEP490-LabOdc/odc-server`)
- `docs/ai/technical-debt/TECH_DEBT_REGISTER.md` and `REFACTORING_ROADMAP.md`
- `docs/ai/architecture/QUALITY_GATES_AND_DOD.md`

## Execution Procedure
1. Query current open issues and PRs (bounded output, read-only `gh` commands) and cross-reference `TD-NNN` items and ADRs.
2. Map each tracked item onto the canonical lifecycle:
   `PROPOSED` → `DISCUSSION` → `ACCEPTED` → `IMPLEMENTED` *(human)* → `VERIFIED` *(evidence confirmed)*.
3. Identify **blockers** (missing decisions, unresolved `Open Questions`, unapproved ADRs, prerequisite `TD-001`/`TD-002` items, missing non-prod test env `TD-011`).
4. Audit **verification evidence** on `IMPLEMENTED` / open-PR items: confirm whether build/test/security/performance evidence is actually attached and valid (`Passed` / `Failed` / `Not executed`).
5. Flag recurring performance bottlenecks, stalled P0/P1 issues, or drift between GitHub Issues and `TECH_DEBT_REGISTER.md`.
6. Produce a prioritized list of **recommended next engineering tasks** with rationale, dependencies, and suggested owner role (human vs. AI governance review/retest).

## Expected Output
- Lifecycle status table, blocker matrix, evidence-gap list, drift notes, and prioritized next-task recommendations.

## Validation Checklist
- [ ] Every status claim cites an actual issue/PR number or register entry.
- [ ] Items lacking verified evidence remain un-verified (never marked `VERIFIED` optimistically).
- [ ] Zero PR merges, approvals, or unverified issue closures performed.

## Stop Conditions
- Stop if `gh` reports auth failure; clearly report GitHub data as `Not executed` and fall back to local `docs/ai/` state only if appropriate.

## Related Skills
- `technical-debt-management`, `test-strategy`, `github-governance-publishing`, `workflow-progress-review`
