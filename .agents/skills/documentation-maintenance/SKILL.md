---
name: documentation-maintenance
description: >-
  Maintains concise, accurate governance documentation in docs/ai/, ADRs in docs/ai/decisions/,
  .agents/ governance files, and root AGENTS.md under Antigravity context budgets.
---

# Documentation Maintenance

## Purpose
Keep AI governance instructions, persistent project knowledge, ADRs, and review documentation accurate, minimal, link-valid, and free of stale implementation instructions or secrets.

## Activation Conditions
- Executing explicit governance architecture maintenance tasks (`AGENTS.md`, `.agents/`, `docs/ai/`, `.github/ISSUE_TEMPLATE/`, `.github/pull_request_template.md`).
- Creating or superseding an ADR (`docs/ai/decisions/`).
- Updating `TECH_DEBT_REGISTER.md`, `REFACTORING_ROADMAP.md`, or `DOCUMENTED_VS_ACTUAL.md`.

## Negative Activation Conditions
- Do NOT activate to modify application source code, tests, POMs, Docker, or CI workflows.
- Do NOT generate verbose filler docs, duplicate rules across files, or commit temporary scratch notes.

## Required Context
- `docs/ai/context/KNOWLEDGE_LIFECYCLE.md`
- `.agents/rules/governance-boundaries.md`
- `docs/ai/decisions/README.md` (if ADR-related)
- The specific target markdown file(s) only

## Execution Procedure
1. Classify the update using `KNOWLEDGE_LIFECYCLE.md` (Stable Knowledge vs. ADR vs. Historical vs. Hypothesis).
2. Confirm every fact against actual code/configs — never document unverified assumptions or planned perf metrics as facts.
3. Preserve immutability of `Accepted` ADRs (mark old `Superseded by ADR-XXXX` and add a new file).
4. Keep `AGENTS.md` strictly `< 24,000` bytes and aggregate rules comfortably below `20,000` est. tokens.
5. Verify all relative markdown links and confirm zero secret literals appear.
6. Run `./.agents/scripts/validate-architecture.sh` and `./.agents/scripts/secret-scan.sh --changed`.
7. When publishing doc updates to GitHub, follow `github-governance-publishing` (governance-only branch, labeled PR, zero app files, human merge).

## Expected Output
- Concise updated governance markdown files + validation script output (`Passed`/`Failed`) + optional governance-only PR reference.

## Validation Checklist
- [ ] `AGENTS.md` remains under `24,000` bytes and rules bundle under `20,000` est. tokens.
- [ ] No broken relative links or retired implementation instructions introduced.
- [ ] Zero secret values or unverified claims promoted as stable facts.

## Stop Conditions
- Stop if documentation contradicts actual code and intended behavior is unclear; record in `DOCUMENTED_VS_ACTUAL.md` and raise for human confirmation.

## Related Skills
- `repository-analysis`, `technical-debt-management`, `architecture-review`, `github-governance-publishing`
