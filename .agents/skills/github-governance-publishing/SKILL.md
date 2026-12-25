---
name: github-governance-publishing
description: >-
  Publishes governance artifacts directly to SEP490-LabOdc/odc-server on GitHub via gh CLI —
  deduplicated 10-field Issues, comments, COMMENT/REQUEST_CHANGES PR reviews, and labeled
  governance-only PRs — strictly enforcing quality gates and prohibiting APPROVE or merge.
---

# GitHub Governance Publishing

## Purpose
Enable autonomous, high-signal, auditable publishing of governance Issues, review feedback, and governance-only Pull Requests while protecting application code and preserving human merge/release authority.

## Activation Conditions
- Publishing validated findings, requirements, task breakdowns, tech debt, or performance bottlenecks as GitHub Issues.
- Posting PR/Issue comments or `COMMENT` / `REQUEST_CHANGES` reviews on existing Pull Requests.
- Opening a labeled governance-only Pull Request (reports, ADRs, governance docs, templates).

## Negative Activation Conditions
- Do NOT activate to push application code, open implementation PRs, run `gh pr review --approve`, run `gh pr merge`, create releases, or publish speculative/duplicate issues.

## Required Context
- `docs/ai/architecture/GITHUB_GOVERNANCE_AND_REVIEW_POLICY.md`
- `.agents/rules/governance-boundaries.md` and `.agents/rules/git-and-pr.md`
- `.github/pull_request_template.md` and matching `.github/ISSUE_TEMPLATE/*.yml`
- Verified finding/requirement/review payload (zero secret values!)

## Execution Procedure
1. **Verify security hygiene:** Confirm zero passwords, tokens, keys, hashes, or PII exist in the payload. For active exploitable `Critical`/`High` security vulnerabilities, **do not** create a public issue — recommend private disclosure / GitHub Security Advisories instead.
2. **For GitHub Issues — enforce 5-point gate:**
   - Search **open AND closed** issues for duplicates:
     `gh issue list -R SEP490-LabOdc/odc-server --state all --search "<keywords>" --limit 30 --json number,title,state,url`
   - Confirm evidence against inspected files/diffs/measurements.
   - Confirm severity and impact.
   - Verify acceptance criteria are testable.
   - Include all **10 required fields** (Clear title, Problem description, Evidence & affected files/locations, Impact & severity, Root cause when established, Recommended solution, Acceptance criteria, Dependencies, Verification strategy, Related issue/PR references) plus lifecycle label/status (`PROPOSED`).
   - Publish using `gh issue create -R SEP490-LabOdc/odc-server ...` with verified existing labels only (`bug`, `enhancement`, `security`, `performance`, `refactor`, `tech-debt`, `documentation`, etc.).
3. **For PR Reviews — enforce 6-point gate:**
   - Verify every finding against the actual diff with exact file paths and line numbers.
   - Distinguish `Confirmed` vs. `Hypothesis`.
   - Explain impact and recommended remediation.
   - Check existing PR comments (including CodeRabbit) to avoid duplicates.
   - Choose ONLY **`--comment`** or **`--request-changes`** (never `--approve` or `-a`).
   - Publish via `gh pr comment` / `gh pr review` (and create follow-up issues for out-of-scope actionable defects).
4. **For Governance-Only PRs:**
   - Verify branch is NOT `main`/`master` and diff contains **zero application files** (`AGENTS.md`, `.agents/**`, `docs/ai/**`, `.github/ISSUE_TEMPLATE/**`, `.github/pull_request_template.md`, or authorized `perf-tests/**` only).
   - Complete `.github/pull_request_template.md` and run `gh pr create -R SEP490-LabOdc/odc-server --label documentation ...`.
   - **Never merge.**
5. Record every published URL, issue/PR number, duplicate-check query, and command exit status honestly.

## Expected Output
- Duplicate-check summary, list of published GitHub URLs/IDs, exact review event used (`COMMENT`/`REQUEST_CHANGES`), and governance verification status table.

## Validation Checklist
- [ ] Open AND closed issues searched before creating any issue.
- [ ] All 10 required fields populated on every created issue.
- [ ] Zero secret literals published.
- [ ] Zero `--approve`, `merge`, `release`, or application-code PR operations performed.

## Stop Conditions
- Stop immediately if `gh` reports auth failure (never run `gh auth login`), if a governance PR diff includes non-governance files, or if a finding lacks verified evidence.

## Related Skills
- `github-pr-review`, `requirement-analysis`, `task-planning`, `technical-debt-management`, `performance-testing`
