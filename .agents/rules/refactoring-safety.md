---
description: Safe refactoring protocol requiring behavior preservation, 8-field plan, approval gates, and rollback strategy.
---

# Refactoring Safety Rules

- **No silent or opportunistic refactoring:** Never mix unrelated refactoring into a feature, bug-fix, or setup task. Log discovered opportunities in `docs/ai/technical-debt/TECH_DEBT_REGISTER.md` instead.
- **Mandatory 8-field brief before editing:** Every refactoring task (even small ones) must explicitly define:
  1. **Current problem** (with file paths and evidence)
  2. **Target improvement** (measurable outcome)
  3. **Affected modules** (including downstream callers of `shared/*`)
  4. **Expected behavior** (what must remain unchanged)
  5. **Compatibility requirements** (REST, gRPC `.proto`, Kafka events, DB schema)
  6. **Risks** (regression, concurrency, config, runtime)
  7. **Validation approach** (characterization tests, compile/test commands, manual checks)
  8. **Rollback strategy** (how to revert cleanly without data loss)
- **Approval gate:** Never start major refactoring (cross-service changes, `odc-common`/`odc-common-lib` contract changes, security filter consolidation, DB migrations, package restructures) without explicit user approval of the plan.
- **Characterization before restructuring:** Because domain test coverage is currently minimal, add targeted characterization/unit tests covering critical behavior before refactoring complex logic (e.g., `payment-service`, `project-service`).
- **Incremental slices:** Break large refactors into small, independently reviewable and revertible steps. Stop and report if an unexpected behavioral mismatch appears.
- **Reference roadmap:** Consult `docs/ai/technical-debt/REFACTORING_ROADMAP.md` before starting any roadmap item.
