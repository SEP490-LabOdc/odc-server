# Quality Gates & Definition of Done (DoD)

A task is **not complete** simply because code, reviews, or documentation were generated. Every task must pass the applicable quality gate below and report check statuses honestly.

## 1. Validation Status Taxonomy (Mandatory)

| Status | Meaning |
| :--- | :--- |
| **`Passed`** | Executed directly in this session and exited cleanly with verified output |
| **`Failed`** | Executed directly and failed (include exact error / blocker) |
| **`Not executed`** | Could not or did not run (state exact reason — e.g., missing DB, Docker, credentials, out of scope) |
| **`Not applicable`** | Check does not apply to the changed files / task type |

Never report an unexecuted check as `Passed`.

## 2. Quality Gates by Task Type

### Architecture Review
- [ ] Actual implemented state verified against source code (not assumed from `project-docs`).
- [ ] Service boundaries, shared-lib dependencies, and gRPC/Kafka/REST contracts checked.
- [ ] Existing ADRs consulted; new architectural choices drafted as `Proposed` ADRs.
- [ ] Every significant finding follows [FINDING_SCHEMA.md](../context/FINDING_SCHEMA.md) with `Confirmed` vs. `Hypothesis` label.
- [ ] No speculative over-engineering (every recommended pattern justified by actual requirements).

### Security Audit
- [ ] Attack surfaces mapped (REST, WebSocket, gRPC, Kafka consumers, PayOS webhooks, S3 uploads, Docker/Traefik, CI/CD).
- [ ] AuthN/AuthZ checked against actual `Role` enum and BOLA/IDOR risks.
- [ ] Secrets/credentials never echoed or pasted into reports (file path + category only).
- [ ] Findings classified by **Severity** and **Confidence** with OWASP/CWE/CVE references where applicable.
- [ ] Prioritized mitigation plan provided without unauthorized infrastructure changes.

### Code Review
- [ ] Change scope and affected modules identified.
- [ ] Correctness, edge cases, null safety, exception handling, and concurrency reviewed.
- [ ] Backward compatibility checked (REST `ApiResponse<T>`, `.proto`, Kafka events, DB entities).
- [ ] Security, performance, and test implications evaluated.
- [ ] Findings complement (do not merely parrot) `.coderabbit.yaml` checks.

### Refactoring Task
- [ ] Mandatory 8-field refactoring brief completed (see `.agents/rules/refactoring-safety.md`).
- [ ] Explicit user approval obtained before any major or cross-service refactoring.
- [ ] Behavior preservation protected (characterization/unit tests before or alongside change).
- [ ] Diff reviewed for zero unrelated edits; rollback strategy documented.
- [ ] Targeted Maven build/test executed (`Passed` or `Not executed` with reason) and tech debt register updated.

### Feature Implementation / Bug Fix
- [ ] Requirements and affected modules confirmed; existing conventions followed.
- [ ] No unapproved breaking API, `.proto`, event, or DB schema changes.
- [ ] Critical paths and error paths covered by meaningful tests (or gap explicitly documented).
- [ ] Security & performance impact assessed.
- [ ] Targeted build/test executed; relevant docs/ADRs updated; secret scan clean.

### Pull Request Readiness
- [ ] `.github/pull_request_template.md` completed accurately.
- [ ] Scope is cohesive and contains no temporary artifacts, logs, or secrets.
- [ ] All checks honestly labeled (`Passed` / `Failed` / `Not executed` / `Not applicable`).
- [ ] Known risks, follow-up debt items, and rollback steps documented.
- [ ] No automatic push/merge/deploy executed without authorization.
