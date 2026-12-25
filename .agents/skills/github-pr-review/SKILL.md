---
name: github-pr-review
description: >-
  Reviews GitHub Pull Requests for SEP490-LabOdc/odc-server via gh CLI, posts inline comments
  and COMMENT/REQUEST_CHANGES reviews after the 6-point gate, and creates follow-up Issues —
  strictly prohibiting APPROVE and merge.
---

# GitHub PR Review

## Purpose
Deliver thorough, high-signal PR reviews coordinated with `.coderabbit.yaml` and `.github/pull_request_template.md`, publishing justified `COMMENT` or `REQUEST_CHANGES` feedback and follow-up Issues without substituting for human approval or merging.

## Activation Conditions
- Reviewing an open GitHub PR by number or URL (`gh pr view`, `gh pr diff`, `gh pr checks`).
- Drafting a governance-only PR body following `.github/pull_request_template.md`.

## Negative Activation Conditions
- Do NOT activate for local-only unpushed snippets with no PR context (use `code-review` directly).
- **Never** run `gh pr review --approve` (or `-a`), `gh pr merge`, or `gh release create`.

## Required Context
- `.agents/rules/git-and-pr.md` and `.agents/rules/governance-boundaries.md`
- `docs/ai/architecture/GITHUB_GOVERNANCE_AND_REVIEW_POLICY.md` (6-point review gate)
- `.github/pull_request_template.md` and `docs/ai/architecture/CI_CD_AND_AUTOMATION.md`
- `docs/ai/context/FINDING_SCHEMA.md`

## Execution Procedure
1. Read PR metadata, changed file list, checks, and existing comments/reviews (bound large diffs):
   - `gh pr view <N> -R SEP490-LabOdc/odc-server --json title,body,baseRefName,headRefName,files,statusCheckRollup,comments,reviews`
   - `gh pr diff <N> -R SEP490-LabOdc/odc-server --name-only`
   - `gh pr checks <N> -R SEP490-LabOdc/odc-server`
2. Check PR hygiene: cohesive scope, no unrelated edits, no secrets/temp files, PR template completeness.
3. Inspect existing CodeRabbit comments so AI findings complement rather than repeat them.
4. Apply `code-review` (+ `api-contract-review`, `security-audit`, `performance-analysis`, `database-review`, `test-strategy` when triggered by changed paths).
5. Verify claimed build/test/perf evidence matches actual checks (note `ci-cd.yml` runs on push to `main`, not PRs — `TD-006`).
6. Pass the **6-point review gate** (verify against actual diff, separate `Confirmed` vs. `Hypothesis`, include file/line refs, explain impact & remediation, avoid duplicate comments, choose `COMMENT` or `REQUEST_CHANGES` only).
7. Publish feedback via `github-governance-publishing` (`gh pr review --comment` or `--request-changes`, inline comments, and deduplicated follow-up Issues for out-of-scope actionable defects).

## Expected Output
- Structured PR review report (`FINDING_SCHEMA.md`), template completeness check, CI/CodeRabbit note, published review URL/event (`COMMENT` | `REQUEST_CHANGES`), and follow-up issue links.

## Validation Checklist
- [ ] All findings verified against actual PR diff lines with zero duplicates against CodeRabbit/prior reviews.
- [ ] Zero `--approve`, `merge`, or application file edits performed.
- [ ] Zero secret literals included in review comments or follow-up issues.

## Stop Conditions
- Stop if `gh` reports auth failure (direct user to reconnect GitHub plugin; never run `gh auth login`).

## Related Skills
- `code-review`, `github-governance-publishing`, `security-audit`, `api-contract-review`, `performance-analysis`, `test-strategy`
