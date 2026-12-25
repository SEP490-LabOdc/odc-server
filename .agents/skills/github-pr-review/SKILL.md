---
name: github-pr-review
description: >-
  Reviews GitHub Pull Requests for SEP490-LabOdc/odc-server using the gh CLI, coordinating with
  .coderabbit.yaml and .github/pull_request_template.md. Use when reviewing an open PR, drafting
  PR feedback, or preparing a PR description.
---

# GitHub PR Review

## Purpose
Deliver thorough, high-signal PR reviews and complete PR descriptions without duplicating CodeRabbit's automated checks or performing unauthorized GitHub writes.

## Activation Conditions
- Reviewing a GitHub PR by number or URL (`gh pr view`, `gh pr diff`, `gh pr checks`).
- Drafting a PR body following `.github/pull_request_template.md`.

## Negative Activation Conditions
- Do NOT activate for local-only unpushed code snippets with no PR context (use `code-review` directly).
- Never post comments, reviews, approvals, or merges unless the user explicitly asks for that specific write action.

## Required Context
- `.agents/rules/git-and-pr.md`
- `.github/pull_request_template.md`
- `docs/ai/architecture/CI_CD_AND_AUTOMATION.md` (CodeRabbit split)
- `docs/ai/context/FINDING_SCHEMA.md`

## Execution Procedure
1. Read PR metadata, changed file list, and check statuses first (bound large diffs):
   - `gh pr view <N> -R SEP490-LabOdc/odc-server --json title,body,baseRefName,headRefName,files,statusCheckRollup`
   - `gh pr diff <N> -R SEP490-LabOdc/odc-server --name-only`
   - `gh pr checks <N> -R SEP490-LabOdc/odc-server`
2. Check PR hygiene: cohesive scope, no unrelated edits, no secrets/temp files, PR template sections filled accurately.
3. Inspect existing CodeRabbit comments (if any) so findings complement rather than repeat them.
4. Apply `code-review` (+ `api-contract-review`, `security-audit`, `performance-analysis`, `database-review` ONLY if triggered by changed paths).
5. Verify test/build evidence claimed in the PR body matches actual checks (note: `ci-cd.yml` runs on push to `main`, not PRs — `TD-006`).
6. Produce structured review output with verdict (`Approve` / `Approve with suggestions` / `Changes requested`). Only post to GitHub if explicitly authorized.

## Expected Output
- Structured PR review report (`FINDING_SCHEMA.md`), template completeness check, CI/CodeRabbit note, and verdict.

## Validation Checklist
- [ ] All read commands used `-R SEP490-LabOdc/odc-server` and bounded output.
- [ ] No unauthorized GitHub write (`comment`, `review`, `merge`) was executed.
- [ ] Cross-service contract and security triggers explicitly evaluated.

## Stop Conditions
- Stop if `gh` reports auth failure (direct user to reconnect GitHub plugin; never run `gh auth login`).

## Related Skills
- `code-review`, `security-audit`, `api-contract-review`, `performance-analysis`
