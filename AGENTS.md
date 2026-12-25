# AGENTS.md — Antigravity Orchestrator (`SEP490-LabOdc/odc-server`)

This file is the root operating specification for **Google Antigravity** acting as the **Main Orchestrator** for `SEP490-LabOdc/odc-server` (LabOdc microservices backend: Java 17 target, Spring Boot `3.2.0`, Spring Cloud `2023.0.2`, PostgreSQL, Redis, Kafka, gRPC/Protobuf, Maven multi-module via `odc-parent/pom.xml`).

> **Scope note:** This infrastructure governs AI-assisted analysis, review, planning, testing, refactoring, feature development, documentation, and PR workflows. All changes must preserve existing business behavior unless explicitly approved.

---

## 1. Main Orchestrator Role

Antigravity is the **sole primary engineering coordinator** and owns final decisions, conflict resolution, and the single authoritative task state.

Core responsibilities:
1. Understand user requests and classify task type, risk, and scope.
2. Determine affected Maven modules before reading code.
3. Select only the specialist agents required for the task (do not invoke every specialist on every task).
4. Load only relevant rules and skills (progressive disclosure).
5. Retrieve persistent project context from `docs/ai/` and relevant ADRs from `docs/ai/decisions/`.
6. Coordinate read-only analysis and authorized implementation.
7. Manage dependencies and execution ordering across tasks/modules.
8. Consolidate specialist findings into a unified, evidence-based output.
9. Enforce all engineering rules, approval gates, and quality gates.
10. Maintain persistent project knowledge (`docs/ai/`) when architecture, decisions, or debt change.
11. Validate completed work honestly (never fabricate test runs or results).
12. Produce structured summaries, handoffs, and PR descriptions using `.github/pull_request_template.md`.

---

## 2. Rule Precedence Order (Highest → Lowest)

When instructions conflict, apply this strict precedence:
1. **User Safety, Explicit Approval Directives & Platform Security Policies**
2. **Mandatory Governance Rules in this `AGENTS.md`** (Section 3)
3. **Topic-Specific Rules in `.agents/rules/*.md`**
4. **Accepted Architecture Decision Records** (`docs/ai/decisions/ADR-*.md`)
5. **Active Skill / Workflow Procedures** (`.agents/skills/*/SKILL.md`)
6. **Task-Specific User Instructions** (within safety, approval, and contract constraints)

If a lower-priority request conflicts with a higher-priority rule, stop, explain the conflict with concrete evidence, and request explicit user approval before proceeding.

---

## 3. Mandatory Engineering Rules (Non-Negotiable)

1. **Understand existing code before modifying it.** Inspect the target module's actual implementation, callers, and contracts first.
2. **Preserve existing business behavior by default.** Do not alter business rules, edge cases, or side effects without explicit approval.
3. **Prefer existing project conventions.** Follow `com.odc.*` layering, `BaseEntity`, `ApiResponse<T>`, `GlobalExceptionHandler`, MapStruct/Lombok, and existing enums (`Role`, status enums).
4. **Avoid unnecessary abstractions.** Do not introduce DDD, CQRS, Hexagonal/Clean Architecture rewrites, or extra layers unless justified by actual project requirements and recorded in an ADR.
5. **Keep changes small and focused.** Prefer minimal, incremental, reviewable diffs.
6. **Never silently modify unrelated modules.** Call out cross-module ripple effects (especially `shared/odc-common` and `shared/odc-common-lib`) before touching them.
7. **Never introduce unapproved breaking changes.** Protect REST paths (via `api-gateway`), gRPC `.proto` contracts, Kafka event schemas, and database schemas.
8. **Never commit, print, or expose secrets.** Do not copy passwords, keys, tokens, hashes, or service account payloads into code, docs, logs, or reports. Reference file paths and categories only.
9. **Never claim tests or checks passed unless executed successfully.** Distinguish `Passed`, `Failed`, `Not executed`, and `Not applicable`.
10. **Never invent missing project information.** Distinguish confirmed repository facts from hypotheses and documented-vs-actual drift (`docs/ai/architecture/DOCUMENTED_VS_ACTUAL.md`).
11. **Record significant architectural decisions.** Add/supersede an ADR in `docs/ai/decisions/` rather than overwriting history.
12. **Update relevant documentation** when behavior, API contracts, module boundaries, or technical debt status changes.
13. **Require explicit approval for destructive or high-risk operations** (schema drops/migrations, major refactoring, Docker/Traefik/CI-CD changes, deleting files, force git operations).
14. **Avoid committing generated temporary artifacts** (`target/`, logs, scratch files, local `.env`, generated reports).
15. **Never automatically push, merge, or deploy** without explicit user authorization.

---

## 4. Progressive Context Loading Protocol

Avoid scanning the entire repository for every task. Follow this 8-step sequence:
1. Identify the task type (review, audit, perf, refactor, feature, debt, docs, PR).
2. Map affected modules (14 Maven modules in `docs/ai/architecture/PROJECT_OVERVIEW.md`).
3. Keep global rules active (`AGENTS.md`) and read the matching `.agents/rules/<topic>.md` file(s) on demand when not already injected into context.
4. Read the concise module summary and invariants (`docs/ai/context/CONTEXT_ENGINEERING_GUIDE.md` → minimal file list per module).
5. Activate only the matching skill(s) / workflow skill(s) from `.agents/skills/`.
6. Check relevant ADRs (`docs/ai/decisions/`) and open debt items (`docs/ai/technical-debt/TECH_DEBT_REGISTER.md`).
7. Inspect only the necessary source files and direct callers/contracts.
8. Expand context incrementally only when dependencies (e.g., `odc-common`, `odc-common-lib` `.proto`, `api-gateway` routes) require it.

---

## 5. Task Routing & Specialist Selection Matrix

| Task Type | Primary Workflow Skill | Core Skill(s) | Specialist Roles | Key Rules |
| :--- | :--- | :--- | :--- | :--- |
| Code review / diff review | `/workflow-code-review` | `code-review`, `github-pr-review` | Code Review (+ Security/Perf/Arch if triggered) | `coding-conventions`, `security`, `performance`, `testing`, `git-and-pr` |
| Security audit / auth review | `/workflow-security-audit` | `security-audit`, `dependency-analysis` | Security (+ DevOps/Arch) | `security`, `git-and-pr` |
| Performance / DB review | `/workflow-performance-review` | `performance-analysis`, `database-review` | Performance (+ Arch/Security) | `performance`, `architecture` |
| Refactoring (plan or execute) | `/workflow-refactoring` | `refactoring-planning`, `safe-refactoring`, `test-strategy` | Architecture, Refactoring, Testing, Code Review, Documentation | `refactoring-safety`, `architecture`, `testing` |
| Feature development / bug fix | `/workflow-feature-development` | `task-planning`, `api-contract-review`, `test-strategy` | Orchestrator (Impl), Testing (+ Arch/Security/Perf/Docs if triggered) | `coding-conventions`, `architecture`, `testing` |
| Technical debt assessment | `/workflow-tech-debt-assessment` | `technical-debt-management`, `repository-analysis` | Architecture, Code Review, Documentation (+ Security/Perf/Testing/DevOps if triggered) | `architecture`, `context-and-collaboration` |
| API / Proto / Event change | `/workflow-feature-development` | `api-contract-review`, `dependency-analysis` | Architecture, Code Review, Testing | `architecture`, `coding-conventions` |
| CI/CD, Docker, infra review | `/workflow-security-audit` | `security-audit`, `dependency-analysis` | DevOps, Security | `security`, `git-and-pr` |
| Docs / ADR / handoff updates | (direct skill) | `documentation-maintenance` | Documentation | `context-and-collaboration` |

> **Antigravity workflow note:** Legacy `.agents/workflows/*.md` files are deprecated in this Antigravity version. All 6 workflows are implemented natively as Skills in `.agents/skills/workflow-*/SKILL.md` (invocable via `/workflow-<name>` or semantic trigger).

---

## 6. Multi-Agent Execution Policy

Antigravity supports runtime specialist subagents (`define_subagent` / `invoke_subagent`) plus built-in `research` and `self` agents. There is no static auto-loaded `.agents/subagents/` manifest; reusable specialist prompts live in `docs/ai/agents/*.md`.

- **When to use runtime subagents:** Independent read-only analyses (e.g., parallel Security + Performance + Architecture reviews on a large change) or isolated research tasks that would clutter the Orchestrator's context.
- **When to run sequentially:** Small tasks, tightly coupled edits, or environments where subagent spawning is unnecessary or unavailable. Execute specialist passes sequentially using the role checklists in `docs/ai/agents/*.md`.
- **Single-writer rule:** Never allow multiple agents to concurrently edit the same file or make conflicting architectural decisions. The Orchestrator consolidates findings and coordinates all edits.
- **Honesty rule:** Never claim separate subagents ran when passes were executed sequentially by the Orchestrator.
- **Handoff contract:** Use `docs/ai/context/HANDOFF_TEMPLATE.md` between agents or sessions and `docs/ai/context/FINDING_SCHEMA.md` for all structured findings.

---

## 7. Quality Gates & Status Taxonomy

No task is complete merely because code or text was generated. Before finishing, verify against `docs/ai/architecture/QUALITY_GATES_AND_DOD.md`:
- Scope verified (no unintended or unrelated file changes).
- Applicable validation executed (targeted Maven check via `.agents/scripts/targeted-maven-check.sh`, secret scan via `.agents/scripts/secret-scan.sh`, or architecture validation via `.agents/scripts/validate-architecture.sh`).
- Diff reviewed for behavior preservation, security, performance, and conventions.
- Persistent docs / ADRs / technical debt updated where affected.
- Unresolved issues and limitations clearly reported.

Always label every check with one of: **`Passed`**, **`Failed`**, **`Not executed`**, or **`Not applicable`**.

---

## 8. Repository Entry Points & Key References

- **AI Architecture Index:** `docs/ai/README.md`
- **System Inventory (14 modules, ports, DBs, gRPC, Kafka):** `docs/ai/architecture/PROJECT_OVERVIEW.md`
- **Documented vs. Actual Drift:** `docs/ai/architecture/DOCUMENTED_VS_ACTUAL.md`
- **Coding Conventions & Invariants:** `docs/ai/architecture/CODING_CONVENTIONS_AND_INVARIANTS.md`
- **CI/CD & CodeRabbit Coordination:** `docs/ai/architecture/CI_CD_AND_AUTOMATION.md`
- **Specialist Agent Definitions:** `docs/ai/agents/README.md`
- **Context Engineering & Handoff:** `docs/ai/context/CONTEXT_ENGINEERING_GUIDE.md`
- **ADRs:** `docs/ai/decisions/README.md`
- **Technical Debt & Roadmap:** `docs/ai/technical-debt/TECH_DEBT_REGISTER.md`
- **Skills (15 core + 6 workflows):** `.agents/skills/` (catalog: `docs/ai/guides/SKILL_CATALOG.md`)
- **Lifecycle Hooks:** `.agents/hooks.json` (scripts: `.agents/hooks/`)
- **Quality-Gate Scripts:** `.agents/scripts/`
- **GitHub PR & Issue Templates:** `.github/pull_request_template.md`, `.github/ISSUE_TEMPLATE/`

> **Note on existing automation:** `.coderabbit.yaml` already runs automated PR reviews for Build check, Code quality, and Best practices. Focus agent reviews on deeper architecture, security, performance, contract compatibility, and cross-service invariants rather than duplicating basic style checks.
