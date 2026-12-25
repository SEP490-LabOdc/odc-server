---
name: safe-refactoring
description: >-
  Executes an already-approved, incremental, behavior-preserving refactoring plan in odc-server
  with characterization checks, minimal diffs, and honest verification. Use ONLY after refactoring
  planning and required approvals are complete.
---

# Safe Refactoring

## Purpose
Carry out approved refactoring slices cleanly without changing business behavior, breaking contracts, or introducing unrelated diffs.

## Activation Conditions
- Executing an approved 8-field refactoring brief (small local refactor or approved slice of a major roadmap item).

## Negative Activation Conditions
- Do NOT activate without a clear refactoring brief and required approval for major/cross-service refactors (run `refactoring-planning` first).
- Do NOT activate for feature development or unapproved architectural rewrites.

## Required Context
- Approved 8-field refactoring brief
- `.agents/rules/refactoring-safety.md` and `.agents/rules/coding-conventions.md`
- Relevant characterization/unit tests (`src/test/**`)

## Execution Procedure
1. Re-verify preconditions: clean scope, approval granted (for major refactors), baseline behavior understood.
2. Add or run targeted characterization tests before restructuring high-risk code (`payment-service`, `user-service`, outbox schedulers, `project-service`).
3. Apply **one small slice** at a time. Preserve public signatures, `ApiResponse<T>` envelopes, `.proto` contracts, Kafka schemas, and DB column mappings.
4. Inspect `git diff` carefully to ensure zero unrelated edits, leftover debug code, or accidental contract changes.
5. Run targeted validation via `./.agents/scripts/targeted-maven-check.sh <module> test` (or `test-compile` + explain blocker if tests cannot execute).
6. Run `./.agents/scripts/secret-scan.sh` on modified files.
7. Update `TECH_DEBT_REGISTER.md` / docs only when the slice is verified.

## Expected Output
- Minimal, clean diff summary; before/after check matrix (`Passed`/`Failed`/`Not executed`/`Not applicable`); handoff block (`HANDOFF_TEMPLATE.md`) and PR summary draft.

## Validation Checklist
- [ ] Diff matches strictly the approved slice.
- [ ] Business behavior and public contracts preserved.
- [ ] Exact Maven command and status reported honestly.

## Stop Conditions
- Stop immediately and report if a test fails unexpectedly, a behavioral difference is discovered, or scope expands into another module or contract.

## Related Skills
- `refactoring-planning`, `test-strategy`, `code-review`, `documentation-maintenance`
