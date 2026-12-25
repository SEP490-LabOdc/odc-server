# ADR-0002: Transition to AI Engineering Governance Assistant & Performance Engineering Governance

- **Status:** Accepted
- **Date:** 2026-12-25
- **Affected Modules:** Repository-wide governance (`AGENTS.md`, `.agents/`, `docs/ai/`, `.github/ISSUE_TEMPLATE/`, `.github/pull_request_template.md`). Zero application source changes.
- **Related Debt / Issues:** `TD-010` (branch protection & token scoping), `TD-011` (baseline SLOs & non-prod perf test harness)

## Context
`ADR-0001` established a native Google Antigravity setup (`AGENTS.md`, `.agents/rules/`, Skills-based workflows, `.agents/hooks.json`, runtime subagents in `docs/ai/agents/`). That initial model permitted autonomous implementation workflows (`/workflow-feature-development`, `/workflow-refactoring`), write-enabled implementation subagents (`refactoring-agent`, `testing-agent`), and blanket blocks on GitHub publishing.

Project governance requirements have evolved:
- Humans must retain sole ownership of application code, business logic, database schemas/migrations, tests, PR approval, merging, and releases.
- AI must serve as an **AI Engineering Governance Assistant** — organizing requirements and tasks, publishing deduplicated GitHub Issues, reviewing PRs (`COMMENT`/`REQUEST_CHANGES` only), opening governance-only PRs, tracking progress/evidence, managing technical debt, and governing **Performance & Reliability Engineering** (planning, safety-gating, orchestrating authorized non-prod tests, analyzing results, and reporting bottlenecks).

## Problem
How to transition the existing Antigravity architecture from autonomous implementation to governance-only AI with autonomous GitHub governance publishing and empirical performance engineering — while enforcing the strongest practical technical restrictions and documenting runtime limitations honestly?

## Considered Alternatives
1. **Option A — Policy-only prose updates (no hook/agent/skill changes):** Minimal effort, but leaves write-enabled agents (`refactoring-agent`, `testing-agent`), implementation workflows, and unguarded shell/edit paths active.
2. **Option B — Full governance-only migration with hook allowlist enforcement, 11 governance roles, 9 lifecycle-aligned workflows, autonomous GitHub governance publishing, and Performance & Reliability Engineering:** Retains the verified native Antigravity structure from `ADR-0001`, removes all app-write capabilities, adds technical `PreToolUse`/`Stop` enforcement, and transparently documents server-side/runtime limitations (`TD-010`).
3. **Option C — Disable AI tooling completely:** Eliminates risk, but forfeits structured requirement analysis, reviews, debt scoring, progress tracking, and performance test governance.

## Decision
Adopt **Option B** (superseding `ADR-0001`'s autonomous implementation operating model while **retaining** `ADR-0001`'s native `.agents/` layout, Skills-based workflows, `.agents/hooks.json` mechanism, and `docs/ai/` knowledge structure):
1. **Operating model:** Governance-only AI (`PROPOSED → DISCUSSION → ACCEPTED → IMPLEMENTED → VERIFIED`). Humans own `IMPLEMENTED`, `APPROVE`, `merge`, and `release`.
2. **Agent restructure (11 roles):** Replace legacy roles with `Engineering Orchestrator`, `Product Analyst`, `Business Analyst`, `Architecture Reviewer`, `Planner`, `Code Reviewer`, `Security Reviewer`, `Performance Reviewer`, `Quality Reviewer`, `Technical Debt Manager`, and `GitHub Coordinator`. Retire write access on `refactoring-agent` and `testing-agent`. All 9 specialist analyst/reviewer/planner/debt-manager subagents enforce `enable_write_tools: false`. Only `github-coordinator` uses `enable_write_tools: true` strictly for `gh` CLI publishing.
3. **Skills & workflows (18 core + 9 workflow skills):** Retire `safe-refactoring`, `workflow-feature-development`, `workflow-refactoring`, and `workflow-tech-debt-assessment`. Add `requirement-analysis`, `github-governance-publishing`, `progress-tracking`, `performance-testing`, and workflows `/workflow-requirement-analysis`, `/workflow-task-planning`, `/workflow-architecture-review`, `/workflow-technical-debt`, `/workflow-progress-review`, and `/workflow-performance-testing` (plus updated `/workflow-code-review`, `/workflow-security-audit`, `/workflow-performance-review`).
4. **GitHub autonomous publishing policy:** Permit direct publishing of deduplicated 10-field Issues (5-point gate), PR/Issue comments, `COMMENT`/`REQUEST_CHANGES` reviews (6-point gate), and labeled governance-only PRs. Hard-block `APPROVE`, `merge`, `release`, pushes to `main`/`master`, force-pushes, and application-code PRs.
5. **Technical enforcement hooks:** Upgrade `pre-edit-safety-guard.sh` (strict governance write allowlist; `force_ask` on `.agents/hooks*` and isolated `perf-tests/**`), `pre-command-safety-guard.sh` (hard-deny app mutations/`APPROVE`/`merge`/`release`/`docker push`; dynamic staged/diff governance checks on `git commit`, `git push`, `gh pr create`; `force_ask` on load-test CLI runs), and `stop-completion-gate.sh` (flags any dirty non-governance path).
6. **Performance & Reliability Engineering:** Add `PERFORMANCE_AND_RELIABILITY_GOVERNANCE.md` covering 6 test types, non-prod Safety Assessment gate, fit-for-purpose tool selection, 18-field report template, and proposed-vs-approved SLO acceptance criteria.
7. **Honest limitations:** Explicitly document local-hook bypass limits, bundled `enable_write_tools` on `github-coordinator`, and GitHub OAuth token scoping (`TD-010`).

## Rationale
Provides defense-in-depth enforcement natively supported by Antigravity, eliminates unapproved code/PR mutations, aligns AI autonomy with high-leverage governance activities, preserves historical knowledge from `ADR-0001`, and adds disciplined empirical performance testing without introducing unrequested application changes.

## Trade-offs
- `github-coordinator` requires `enable_write_tools: true` because Antigravity does not provide a `gh`-only tool group; containment relies on hooks + prompt constraints.
- Shell-based command guards cannot achieve kernel-level sandboxing against deliberately obfuscated scripts; server-side GitHub branch protection and fine-grained tokens remain essential (`TD-010`).
- Governance-only workflow prevents AI from opening ready-to-merge bug-fix PRs, intentionally trading speed for human ownership and safety.

## Consequences
- **Positive:** Zero AI write access to application source/tests/builds/infra; consistent 10-field GitHub Issues and 6-point PR reviews; formal 18-field performance reporting and non-prod safety gating; auditable validation via `./.agents/scripts/validate-architecture.sh`.
- **Negative / Costs:** Human engineers must execute all `IMPLEMENTED` tasks and PR merges; maintaining `docs/ai/` and `TD-010`/`TD-011` requires ongoing coordination.
- **Follow-up Actions:** Configure GitHub branch protection/rulesets and fine-grained tokens (`TD-010`); define baseline SLOs and authorized non-prod performance testing environment (`TD-011`); validate future governance updates via `validate-architecture.sh`.
