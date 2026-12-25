# Quality Gates & Definition of Done (DoD)

A governance task is **not complete** simply because text, reports, or drafts were generated. Every task must pass the applicable quality gate below and report statuses honestly.

## 1. Canonical Lifecycle & Validation Status Taxonomy

**Governance Lifecycle:**
`PROPOSED` → `DISCUSSION` → `ACCEPTED` → `IMPLEMENTED` *(human only)* → `VERIFIED` *(evidence confirmed / retested)*

| Status | Meaning |
| :--- | :--- |
| **`Passed`** | Executed directly in this session and exited cleanly with verified output |
| **`Failed`** | Executed directly and failed (include exact error / blocker) |
| **`Not executed`** | Could not or did not run (state exact blocker — e.g., missing non-prod env, DB, Docker, credentials) |
| **`Not applicable`** | Check does not apply to the task type / changed files |

Never report an unexecuted check or planned performance test as `Passed`.

## 2. Governance Quality Gates by Workflow

### Requirement Analysis
- [ ] Cited modules, routes, and `com.odc.common.constant.Role` values verified against actual code.
- [ ] Ambiguities, conflicting rules, and non-goals explicitly surfaced (never guessed).
- [ ] Testable acceptance criteria cover happy path, errors, authz, idempotency, and contracts.
- [ ] Lifecycle labeled `PROPOSED`; human stakeholders flagged for `Open Questions`.

### Task Planning (incl. Refactoring Proposals)
- [ ] Work decomposed into small, dependency-ordered, reversible human-implemented slices.
- [ ] Cross-service contracts (`api-gateway`, `.proto`, Kafka, DB) and blockers (`TD-001`, `TD-002`, `TD-011`) mapped.
- [ ] Refactoring proposals include all **8 mandatory fields** (`.agents/rules/refactoring-safety.md`).
- [ ] Zero application source code or tests modified.

### Code Review
- [ ] Exact diff scope and affected Maven modules verified.
- [ ] Correctness, edge cases, null safety, exceptions, concurrency, and **potential performance regressions** reviewed.
- [ ] Backward compatibility, security/DoS, and test-evidence gaps checked.
- [ ] Findings complement (do not duplicate) `.coderabbit.yaml` checks.
- [ ] Review action is **`COMMENT`** or **`REQUEST_CHANGES`** only (never **`APPROVE`**).

### Security Audit
- [ ] Attack surfaces mapped (REST, WebSocket, gRPC, Kafka, PayOS, OTP, S3, DoS/resource exhaustion, Docker/Traefik, CI).
- [ ] AuthN/AuthZ checked against actual `Role` enum and BOLA/IDOR risks.
- [ ] ZERO secrets/credentials printed or published (file path + key name only).
- [ ] Active exploitable `Critical`/`High` exposures routed to **private disclosure / GitHub Security Advisories**.
- [ ] Findings include **Severity**, **Confidence**, `Confirmed`/`Hypothesis`, and OWASP/CWE/CVE refs.

### Architecture Review
- [ ] Actual implemented topology verified against source (not assumed from `project-docs`).
- [ ] Service boundaries, shared-lib coupling, scalability/resource utilization, and contracts evaluated.
- [ ] Trade-off analysis compares realistic alternatives (no unjustified DDD/CQRS/microservices).
- [ ] Existing ADRs consulted; significant proposals drafted as `Proposed` ADRs (never overwriting `Accepted`).

### Performance Review & Performance Testing
- [ ] Findings strictly labeled **`Confirmed (measured)`** or **`Hypothesis (static analysis)`**.
- [ ] **Safety Assessment passed** before any load/stress/soak/spike execution (explicitly authorized non-prod env, safe data, isolated external APIs).
- [ ] Tool selection fits actual `odc-server` stack and needs (no indiscriminate tool installs).
- [ ] Completed tests contain all **18 mandatory report fields** (`PERFORMANCE_AND_RELIABILITY_GOVERNANCE.md`).
- [ ] Undefined SLO/SLA thresholds explicitly marked **`Proposed`**. Zero fabricated metrics.

### Technical Debt
- [ ] Deduplicated against `TECH_DEBT_REGISTER.md` and open+closed GitHub Issues.
- [ ] All 11 required register fields populated (zero secrets); recurring perf bottlenecks linked.
- [ ] Priority score calculated transparently via `(R*3 + I*2 + D) / E`.

### Progress Review
- [ ] Every status claim cites a real issue/PR number or register entry.
- [ ] Items mapped accurately to `PROPOSED`–`VERIFIED` with blockers clearly listed.
- [ ] Items lacking verified evidence remain un-verified (never optimistically closed).

## 3. GitHub Autonomous Publishing Gates

### GitHub Issue Publishing (5-Point Gate)
1. [ ] Evidence confirmed against inspected code, diff, or measurement.
2. [ ] **Open AND closed** GitHub Issues searched for duplicates.
3. [ ] Severity and impact confirmed (no low-value noise issues).
4. [ ] All **10 required issue fields** present with objectively testable acceptance criteria.
5. [ ] Related issues, PRs, `TD-NNN`, and `ADR-NNNN` references linked.

### GitHub Review Publishing (6-Point Gate)
1. [ ] Every finding verified against the actual PR diff.
2. [ ] `Confirmed` findings clearly separated from `Hypothesis` / potential risks.
3. [ ] Exact file paths and line references included.
4. [ ] Impact and recommended remediation clearly explained.
5. [ ] Zero duplicate comments vs. CodeRabbit or prior reviews.
6. [ ] Action is **`COMMENT`** or **`REQUEST_CHANGES`** only (**never `APPROVE`**).

### Governance-Only PR Readiness
- [ ] Dedicated non-`main` branch; diff contains **zero application source/test/build/infra files**.
- [ ] `.github/pull_request_template.md` completed with migration/change summary, validation evidence, and known limitations.
- [ ] PR clearly labeled (e.g., `documentation`); **never merged automatically**.
- [ ] Secret scan (`./.agents/scripts/secret-scan.sh --changed`) and architecture validation (`./.agents/scripts/validate-architecture.sh`) **`Passed`**.
