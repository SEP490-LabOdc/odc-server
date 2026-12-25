# Governance Agent Architecture, Responsibility & Permission Matrix

Antigravity does not auto-load static `.agents/subagents/` manifests. Reusable governance role specs live in `docs/ai/agents/` and execute in **two honest modes**:
1. **Runtime Subagent Mode** (ideal for parallel independent read-only reviews): **Engineering Orchestrator** calls `define_subagent` using the YAML block in the specialist's file and invokes it via `invoke_subagent`.
2. **Sequential Role-Pass Mode** (when spawning subagents is unnecessary or unavailable): **Engineering Orchestrator** applies each specialist checklist sequentially and states honestly that passes were sequential (never claiming separate subagents ran).

## 1. Previous vs. New Agent Migration Map

| Legacy Agent (Pre-Migration) | Status | New Governance Role | Key Change |
| :--- | :--- | :--- | :--- |
| `orchestrator.md` | Replaced | **Engineering Orchestrator** ([orchestrator.md](orchestrator.md)) | Removed app-implementation authority; governance-only coordinator |
| `architecture-agent.md` | Replaced | **Architecture Reviewer** ([architecture-reviewer.md](architecture-reviewer.md)) | Added scalability/topology scope (absorbed DevOps architecture) |
| `code-review-agent.md` | Replaced | **Code Reviewer** ([code-reviewer.md](code-reviewer.md)) | Removed `Approve` verdict; `COMMENT` / `REQUEST_CHANGES` only |
| `security-agent.md` | Replaced | **Security Reviewer** ([security-reviewer.md](security-reviewer.md)) | Added DoS/resource-exhaustion scope (absorbed DevOps security) |
| `performance-agent.md` | Replaced | **Performance Reviewer** ([performance-reviewer.md](performance-reviewer.md)) | Expanded to Performance & Reliability Engineering + 6 test types |
| `refactoring-agent.md` | **Retired (write removed)** | **Planner** ([planner.md](planner.md)) | Converted from write-enabled refactor executor to read-only planner |
| `testing-agent.md` | **Retired (write removed)** | **Quality Reviewer** ([quality-reviewer.md](quality-reviewer.md)) | Converted from `src/test/**` author to read-only evidence reviewer |
| `devops-agent.md` | **Absorbed** | **Architecture Reviewer** + **Security Reviewer** | Split topology/CI parity vs. Docker/Traefik/CI security |
| `documentation-agent.md` | **Absorbed** | **Engineering Orchestrator** + **Technical Debt Manager** | Governance doc maintenance stays under Orchestrator |
| *(New)* | Added | **Product Analyst** ([product-analyst.md](product-analyst.md)) | Requirements analysis, ambiguity detection, issue drafting |
| *(New)* | Added | **Business Analyst** ([business-analyst.md](business-analyst.md)) | Business rules, `Role` mapping, testable acceptance criteria |
| *(New)* | Added | **Technical Debt Manager** ([technical-debt-manager.md](technical-debt-manager.md)) | Formula scoring, recurring perf debt, roadmap tracking |
| *(New)* | Added | **GitHub Coordinator** ([github-coordinator.md](github-coordinator.md)) | Dedicated publisher for Issues, comments, reviews, governance PRs |

> **Result:** **Zero** implementation agents retain write access to application source code or tests.

## 2. Agent Responsibility Matrix (11 Governance Roles)

| Agent | Spec File | Primary Skills | Owned Governance Outputs |
| :--- | :--- | :--- | :--- |
| **Engineering Orchestrator** | [orchestrator.md](orchestrator.md) | `workflow-*`, `documentation-maintenance`, `progress-tracking` | Consolidated reports, task state, `docs/ai/*`, authorized perf-test orchestration |
| **Product Analyst** | [product-analyst.md](product-analyst.md) | `requirement-analysis`, `repository-analysis` | Requirement clarity, ambiguities, scope/non-goals, draft issues |
| **Business Analyst** | [business-analyst.md](business-analyst.md) | `requirement-analysis`, `api-contract-review` | Business rules, `Role` matrix, testable acceptance criteria |
| **Architecture Reviewer** | [architecture-reviewer.md](architecture-reviewer.md) | `architecture-review`, `api-contract-review`, `dependency-analysis` | Architecture/scalability findings, `Proposed` ADRs |
| **Planner** | [planner.md](planner.md) | `task-planning`, `refactoring-planning`, `dependency-analysis` | Dependency-ordered tasks, 8-field refactoring briefs |
| **Code Reviewer** | [code-reviewer.md](code-reviewer.md) | `code-review`, `github-pr-review`, `api-contract-review` | Prioritized diff findings, inline comments, `COMMENT`/`REQUEST_CHANGES` |
| **Security Reviewer** | [security-reviewer.md](security-reviewer.md) | `security-audit`, `dependency-analysis` | Redacted OWASP/CWE/CVE/DoS findings, advisory vs. issue routing |
| **Performance Reviewer** | [performance-reviewer.md](performance-reviewer.md) | `performance-analysis`, `performance-testing`, `database-review` | Static & empirical bottlenecks, test plans, 18-field perf reports |
| **Quality Reviewer** | [quality-reviewer.md](quality-reviewer.md) | `test-strategy`, `progress-tracking` | Test-gap matrix, evidence verification verdicts |
| **Technical Debt Manager** | [technical-debt-manager.md](technical-debt-manager.md) | `technical-debt-management`, `repository-analysis` | `TD-NNN` scores, recurring perf debt, roadmap priorities |
| **GitHub Coordinator** | [github-coordinator.md](github-coordinator.md) | `github-governance-publishing`, `github-pr-review` | Published Issues, comments, reviews, labeled governance-only PRs |

## 3. Agent Permission Matrix

| Agent | `enable_write_tools` | App Source Read | App Source / Test Write | Governance Docs Write | Perf Test Exec (Auth Non-Prod) | GitHub Issues & Comments | GitHub PR Review (`COMMENT` / `REQUEST_CHANGES`) | Governance PR Create | PR `APPROVE` / `merge` / `release` |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **Engineering Orchestrator** | Main session | Yes | **DENY** | Yes (governance paths) | Guarded (`force_ask`) | Via Coordinator | Via Coordinator | Via Coordinator | **DENY** |
| **Product Analyst** | `false` | Yes | **DENY** | No | No | No | No | No | **DENY** |
| **Business Analyst** | `false` | Yes | **DENY** | No | No | No | No | No | **DENY** |
| **Architecture Reviewer** | `false` | Yes | **DENY** | No | No | No | No | No | **DENY** |
| **Planner** | `false` | Yes | **DENY** | No | No | No | No | No | **DENY** |
| **Code Reviewer** | `false` | Yes | **DENY** | No | No | No | No | No | **DENY** |
| **Security Reviewer** | `false` | Yes | **DENY** | No | No | No | No | No | **DENY** |
| **Performance Reviewer** | `false` | Yes | **DENY** | No | Plan/Analyze only | No | No | No | **DENY** |
| **Quality Reviewer** | `false` | Yes | **DENY** | No | No | No | No | No | **DENY** |
| **Technical Debt Manager** | `false` | Yes | **DENY** | No | No | No | No | No | **DENY** |
| **GitHub Coordinator** | `true` (for `gh`) | Yes | **DENY** | Guarded (branch/PR only) | No | **Yes** (5-pt gate) | **Yes** (6-pt gate) | **Yes** (labeled, 0 app files) | **DENY** |

## 4. Enforcement Mechanisms vs. Documented Runtime Limitations

Do **not** claim a restriction is technically enforced when it is only policy-documented.

| Control | Enforcement Type | Status & Exact Limitation |
| :--- | :--- | :--- |
| Blocking edits to `domain-services/`, `infrastructure/`, `shared/`, `odc-parent/`, `docker/`, `.github/workflows/`, `.coderabbit.yaml`, `src/test/**` | **Technical** (`pre-edit-safety-guard.sh` `deny`) | Blocks file-edit tools (`write_to_file`, `replace_file_content`, `multi_replace_file_content`). Cannot prevent a user outside Antigravity from editing files. |
| Blocking non-governance files in `git commit` / `git push` / `gh pr create` | **Technical** (`pre-command-safety-guard.sh` `deny`) | Inspects staged files & `origin/main...HEAD` diff. Obfuscated shell scripts/subshells (`python -c`, `eval`) could evade regex inspection (defense-in-depth, not a kernel sandbox). |
| Blocking `gh pr merge`, `gh pr review --approve`, `gh release create`, `git push main`, `git push --force`, `docker push` | **Technical** (`pre-command-safety-guard.sh` `deny`) | Pattern-based command guard. Server-side protection requires GitHub branch protection & scoped fine-grained tokens (`TD-010`). |
| Guarding `.agents/hooks*`, `perf-tests/**`, load-test CLI runs (`k6`, `jmeter`, `locust`, `wrk`, `ab`, `gatling`) | **Technical** (`force_ask` prompt) | Prompts human confirmation before running or editing guarded items. |
| Catching leaked non-governance files or secrets at session end | **Technical** (`stop-completion-gate.sh`) | Flags dirty non-governance paths, conflict markers, and high-confidence secret literals. |
| Read-only specialist isolation (`enable_write_tools: false`) | **Technical** (Antigravity `define_subagent`) | Removes write/shell tools on 9 of 10 specialist subagents. Antigravity does not offer a `gh`-only tool group, so `github-coordinator` has `enable_write_tools: true` and relies on hooks + prompt discipline. |
| GitHub OAuth token permissions | **Policy / External Limitation** | The connected `github` plugin token can carry repository write/merge scopes beyond governance-only needs; server-side branch protection/ruleset enforcement is tracked in `TD-010`. |
| Static subagent auto-discovery | **Platform Limitation** | `.agents/subagents/` is not auto-loaded; role specs are invoked dynamically via `define_subagent` or executed sequentially with honest reporting. |
| Unix hook portability | **Platform Limitation** | `.agents/hooks/*.sh` require `bash` + `python3` (POSIX/WSL on Windows). |

## 5. Multi-Agent Governance Collaboration Protocol

1. **Classify & scope:** Engineering Orchestrator maps workflow, lifecycle stage (`PROPOSED → DISCUSSION → ACCEPTED → IMPLEMENTED → VERIFIED`), risk, and affected modules.
2. **Select minimum specialists:** Choose only required roles from Section 2 (parallel read-only `invoke_subagent` allowed for independent reviewers).
3. **Provide minimal context:** Pass module paths, matching `.agents/rules/`, ADRs, and contracts — never dump the entire repository.
4. **Structured outputs:** Every specialist returns [FINDING_SCHEMA.md](../context/FINDING_SCHEMA.md) entries and a [HANDOFF_TEMPLATE.md](../context/HANDOFF_TEMPLATE.md) block.
5. **Consolidate & resolve conflicts:** Deduplicate findings, surface trade-offs (e.g., caching vs. authz freshness), and escalate business/risk decisions to humans.
6. **Gate before GitHub publishing:** Verify 5-point issue gate / 6-point review gate / governance-PR diff check before invoking **GitHub Coordinator**.
7. **Human implementation boundary:** Never remediate application findings directly; leave `IMPLEMENTED` strictly to human engineers.
8. **Evidence & re-verification:** Track PRs/evidence via **Quality Reviewer** (and retest via **Performance Reviewer**) before advancing items to `VERIFIED`.
