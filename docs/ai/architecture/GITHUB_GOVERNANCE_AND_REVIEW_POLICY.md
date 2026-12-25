# GitHub Governance, Autonomous Publishing & Code Review Policy

> **Canonical Policy:** Governs how the **AI Engineering Governance Assistant** (via **GitHub Coordinator**) interacts with `SEP490-LabOdc/odc-server` on GitHub.

## 1. Operating Principle

AI has permission to publish **governance artifacts** directly to GitHub without individual pre-approval once all applicable quality gates pass. AI **never** publishes application implementation code, approves PRs on behalf of humans, merges PRs, or creates releases.

All items follow the canonical lifecycle:
**`PROPOSED → DISCUSSION → ACCEPTED → IMPLEMENTED → VERIFIED`**
*(Only humans perform `IMPLEMENTED`, final PR `APPROVE`, and `merge`/`release`.)*

---

## 2. Autonomous GitHub Issues Policy

### Allowed Categories
- Bugs and defects (`bug`)
- Security vulnerabilities — redacted only (`security`)
- Performance problems and confirmed bottlenecks (`performance`)
- Architecture concerns and contract proposals (`documentation` / `enhancement`)
- Technical debt (`tech-debt`)
- Feature requirements (`enhancement`)
- Refactoring proposals (`refactor`)
- Follow-up actions from code reviews (`bug`, `refactor`, `tech-debt`, etc.)

> **Active security disclosure rule:** Never publish real credentials, tokens, keys, hashes, or PII. For active exploitable `Critical`/`High` vulnerabilities, do **not** create a public issue — recommend private disclosure / GitHub Security Advisories instead.

### Mandatory 10 Fields on Every Issue
1. **Clear title** (matching `.github/ISSUE_TEMPLATE/*.yml` prefix, e.g., `[Bug]:`, `[Security]:`, `[Perf]:`)
2. **Problem description**
3. **Evidence and affected files/locations** (exact paths, lines, configs, or measured results; zero secrets)
4. **Impact and severity** (`Critical` / `High` / `Medium` / `Low` / `Info`, plus `Confirmed` vs. `Hypothesis`)
5. **Root cause** (when established; explicitly mark `Not yet established` otherwise)
6. **Recommended solution** (minimal, safe, human-implemented remediation)
7. **Acceptance criteria** (concrete, objectively testable)
8. **Dependencies** (prerequisite issues, `TD-NNN`, ADRs, approvals, or `None`)
9. **Verification strategy** (exact Maven check, test case, manual check, or perf retest)
10. **Related issue/PR references** (or `None`)

### 5-Point Pre-Publish Quality Gate (Issues)
1. **Confirm the evidence** against actual repository files, diffs, or measurements.
2. **Check for duplicates** across **open AND closed** issues:
   ```bash
   gh issue list -R SEP490-LabOdc/odc-server --state all --search "<keywords>" --limit 30 --json number,title,state,url
   ```
3. **Confirm severity and impact** (never inflate severity or file low-value noise).
4. **Ensure acceptance criteria are testable** (objective pass/fail checks).
5. **Link related issues and PRs** (and corresponding `TD-NNN` / `ADR-NNNN` IDs).

---

## 3. Governance-Only Pull Requests Policy

### Permitted Content
- Architecture review reports
- Security assessment reports (redacted)
- Performance review / assessment reports
- Technical debt assessments & roadmap updates
- `Proposed` / `Accepted` ADRs and governance documentation updates (`AGENTS.md`, `.agents/`, `docs/ai/`, `.github/ISSUE_TEMPLATE/`, `.github/pull_request_template.md`)

### Strictly Prohibited Content
- Any application source code, business logic, DB migrations, app tests (`**/src/test/**`), POM changes, Docker/Traefik changes, CI workflow edits, or `.coderabbit.yaml` edits.

### Requirements
- Branch from latest `origin/main` (never push directly to `main`/`master`).
- Verify diff contains **governance-only paths** before commit, push, and `gh pr create`.
- Label clearly with an existing repository label (e.g., `--label documentation`; if a `governance` label is later created by repo owners, add it).
- Complete `.github/pull_request_template.md` including migration/change summary, changed files, validation evidence, and known limitations.
- **Never auto-merge or approve.** Human owners review and merge.

---

## 4. Code Review Policy (Existing Application PRs)

### AI MAY
- Inspect the PR diff, metadata, checks, and existing comments (including `.coderabbit.yaml` output).
- Analyze affected modules, contracts, security/DoS, performance regressions, and test evidence.
- Run permitted read-only validation checks (e.g., targeted Maven `test-compile` / `test`, `secret-scan.sh`).
- Post inline review comments on actual diff lines.
- Submit **`COMMENT`** or **`REQUEST_CHANGES`** reviews when justified.
- Create deduplicated 10-field follow-up GitHub Issues for out-of-scope defects or technical debt.

### AI MUST NOT
- Submit **`APPROVE`** (`gh pr review --approve` / `-a` / `APPROVE` API event).
- Merge, close, or release PRs.
- Auto-remediate defects by pushing commits to the PR branch.
- Duplicate basic style/enum hints already posted by CodeRabbit without higher-value context.

### 6-Point Pre-Publish Quality Gate (PR Reviews)
1. **Verify findings against the actual diff** (no guesses from stale memory).
2. **Distinguish `Confirmed` findings from `Hypothesis` / potential risks.**
3. **Include exact file paths and line references.**
4. **Explain concrete impact and recommended remediation.**
5. **Avoid duplicate comments** against CodeRabbit or prior human/AI reviews.
6. **Select the appropriate review action:** **`COMMENT`** or **`REQUEST_CHANGES`** only (never `APPROVE`).

---

## 5. Available Repository Labels (Verified)
Existing labels verified on `SEP490-LabOdc/odc-server`:
`bug`, `documentation`, `duplicate`, `enhancement`, `good first issue`, `help wanted`, `invalid`, `question`, `wontfix`, `refactor`, `security`, `performance`, `tech-debt`.
*(Use existing labels only; do not pass non-existent label names to `gh` commands.)*
