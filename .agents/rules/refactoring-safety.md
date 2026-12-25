---
description: Governance rules for refactoring proposals — mandatory 8-field brief, human-only execution, risk assessment, and review follow-up.
---

# Refactoring Proposal & Safety Rules

- **No AI refactoring execution:** AI MUST NOT refactor application source code, tests, schemas, or builds directly. All refactoring proposals are delivered as GitHub Issues and governance docs for **human implementation**.
- **Mandatory 8-field refactoring brief:** Every refactoring proposal (even small ones) must specify:
  1. **Current problem** (verified file paths and evidence)
  2. **Target improvement** (measurable outcome)
  3. **Affected modules** (including downstream callers of `shared/*`)
  4. **Expected behavior** (business invariants that must remain unchanged)
  5. **Compatibility requirements** (REST, gRPC `.proto`, Kafka events, DB schema)
  6. **Risks** (regression, concurrency, config, runtime)
  7. **Validation approach** (characterization tests required before human edits, Maven checks, manual verification)
  8. **Rollback strategy** (clean revert plan without data loss)
- **Characterization prerequisite:** Because domain test coverage is currently minimal (`TD-001`), flag required human-authored characterization/unit tests before recommending structural edits to high-risk flows (`payment-service`, `project-service`, `user-service`, outbox schedulers).
- **Incremental slicing:** Recommend small, independently reviewable and revertible human PRs (e.g., one service per PR for cross-cutting changes like `TD-005`).
- **Roadmap alignment:** Consult `docs/ai/technical-debt/REFACTORING_ROADMAP.md` and `TECH_DEBT_REGISTER.md` before proposing work; track proposals through `PROPOSED → DISCUSSION → ACCEPTED → IMPLEMENTED → VERIFIED`.
- **Follow-up review:** Once a human opens a refactoring PR, review it via `/workflow-code-review` against the 8-field brief and preserved behavior.
