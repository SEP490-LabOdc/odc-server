# Specialist Agent Definitions & Collaboration Protocol

Antigravity does not auto-load static `.agents/subagents/` manifests. Instead, reusable specialist role specs live here in `docs/ai/agents/` and can be executed in **two honest modes**:

1. **Runtime Subagent Mode** (when parallel independent read-only analysis helps): the Orchestrator calls `define_subagent` using the prompt block inside the specialist's file and launches it via `invoke_subagent`.
2. **Sequential Role-Pass Mode** (default for small/coupled tasks or when subagent spawning is unavailable): the Orchestrator applies the specialist checklist sequentially in the main session and states clearly that passes were executed sequentially (never claiming separate agents ran).

## 1. Agent Responsibility Matrix

| Agent | Spec File | Write Access | Primary Skills | Owned Artifacts |
| :--- | :--- | :---: | :--- | :--- |
| **Orchestrator** | [orchestrator.md](orchestrator.md) | Full (authorized) | `task-planning`, `workflow-*` | Task state, consolidated plan, final summary, PR body |
| **Architecture Agent** | [architecture-agent.md](architecture-agent.md) | Read-only (proposes ADRs) | `architecture-review`, `api-contract-review`, `dependency-analysis`, `repository-analysis` | Architecture findings, `Proposed` ADRs |
| **Code Review Agent** | [code-review-agent.md](code-review-agent.md) | Read-only | `code-review`, `github-pr-review`, `api-contract-review` | Prioritized review findings |
| **Security Agent** | [security-agent.md](security-agent.md) | Read-only | `security-audit`, `dependency-analysis` | OWASP/CWE/CVE findings (redacted) |
| **Performance Agent** | [performance-agent.md](performance-agent.md) | Read-only | `performance-analysis`, `database-review` | Confirmed/suspected bottlenecks + measurement plans |
| **Refactoring Agent** | [refactoring-agent.md](refactoring-agent.md) | Write (after approval) | `refactoring-planning`, `safe-refactoring` | 8-field briefs, minimal incremental diffs |
| **Testing Agent** | [testing-agent.md](testing-agent.md) | Write (tests only) | `test-strategy` | Coverage gap reports, targeted JUnit/IT tests |
| **DevOps Agent** | [devops-agent.md](devops-agent.md) | Read-only (write needs explicit approval) | `dependency-analysis`, `security-audit` | Docker/Traefik/CI/observability findings |
| **Documentation Agent** | [documentation-agent.md](documentation-agent.md) | Write (`docs/ai/`, ADRs, debt) | `documentation-maintenance`, `technical-debt-management` | `docs/ai/*`, ADR index, tech debt register |

## 2. 10-Step Multi-Agent Collaboration Protocol

1. **Identify objective:** Orchestrator classifies task type, risk, and acceptance criteria.
2. **Select specialists:** Pick the *minimum* set required (see `AGENTS.md` Section 5).
3. **Scope context:** Provide each specialist only relevant module paths, rules, ADRs, and contracts — never dump the entire repo.
4. **Produce structured findings:** Every specialist returns findings in [FINDING_SCHEMA.md](../context/FINDING_SCHEMA.md) and closes with a [HANDOFF_TEMPLATE.md](../context/HANDOFF_TEMPLATE.md) block.
5. **Consolidate:** Orchestrator deduplicates findings and merges them into a single authoritative report.
6. **Resolve conflicts:** Surface trade-offs (e.g., caching vs. authorization freshness), consult ADRs, and decide — escalating business/risk decisions to the user.
7. **Unified plan:** Produce one ordered, incremental plan with risks, dependencies, and validation commands.
8. **Authorized implementation:** Begin edits only after required approval gates are satisfied. **Single-writer rule:** never allow concurrent edits to the same file.
9. **Validate:** Execute targeted Maven, secret-scan, or architecture validation checks and label each `Passed` / `Failed` / `Not executed` / `Not applicable`.
10. **Persist knowledge:** Update `docs/ai/architecture/`, ADRs, or `TECH_DEBT_REGISTER.md` if stable facts or debt status changed.

## 3. Parallelism Rules

- Parallel execution (`invoke_subagent`) is permitted **only** for independent read-only tasks (e.g., Security + Performance + Architecture analysis).
- Never launch parallel write-enabled subagents targeting overlapping modules or `shared/*`.
- Do not invoke every specialist on every task; routine single-service bug fixes typically need only Orchestrator + Testing (+ Security if auth/payment touched).
