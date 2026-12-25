---
name: documentation-maintenance
description: >-
  Maintains concise, accurate persistent knowledge in docs/ai/, ADRs in docs/ai/decisions/, and
  root AGENTS.md under Antigravity context budgets. Use when architecture, APIs, workflows, rules,
  or debt statuses change.
---

# Documentation Maintenance

## Purpose
Keep AI agent instructions and project knowledge accurate, minimal, link-valid, and free of stale assumptions or secrets.

## Activation Conditions
- After adding/removing modules, ports, DBs, routes, `.proto` files, roles, skills, hooks, or workflows.
- Creating or superseding an ADR (`docs/ai/decisions/`).
- Closing or updating a technical debt item or syncing `DOCUMENTED_VS_ACTUAL.md`.

## Negative Activation Conditions
- Do NOT activate to generate verbose filler docs, duplicate rules across multiple files, or commit temporary scratch notes.

## Required Context
- `docs/ai/context/KNOWLEDGE_LIFECYCLE.md`
- `docs/ai/decisions/README.md` (if ADR-related)
- The specific target markdown file(s) only

## Execution Procedure
1. Classify the update using `KNOWLEDGE_LIFECYCLE.md` (Stable Knowledge vs. ADR vs. Historical vs. Hypothesis).
2. Confirm every fact against actual code/configs — never document unverified assumptions as facts.
3. Preserve immutability of `Accepted` ADRs (mark old `Superseded by ADR-XXXX` and add a new file).
4. Keep `AGENTS.md` strictly `< 24,000` bytes and avoid duplicating facts across `.agents/rules/` and `docs/ai/`.
5. Check all relative markdown links and ensure zero secret literals appear.
6. Run `./.agents/scripts/validate-architecture.sh` after modifying `AGENTS.md`, `.agents/`, or `docs/ai/`.

## Expected Output
- Concise updated markdown files + validation script output (`Passed`/`Failed`).

## Validation Checklist
- [ ] `AGENTS.md` remains under `24,000` bytes.
- [ ] No broken relative links introduced.
- [ ] Zero secret values or unverified claims promoted as stable facts.

## Stop Conditions
- Stop if documentation contradicts actual code and you cannot determine which represents intended behavior; record in `DOCUMENTED_VS_ACTUAL.md` and ask.

## Related Skills
- `repository-analysis`, `technical-debt-management`, `architecture-review`
