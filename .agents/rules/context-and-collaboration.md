---
description: Context management, knowledge lifecycle, handoff format, and 11-role governance collaboration rules.
---

# Context & Collaboration Rules

- **Progressive loading:** Follow the 8-step loading protocol in `AGENTS.md` and `docs/ai/context/CONTEXT_ENGINEERING_GUIDE.md`. Do not read the full repository when a task targets one module.
- **Knowledge lifecycle:** Respect the 5 categories in `docs/ai/context/KNOWLEDGE_LIFECYCLE.md`:
  - *Stable Project Knowledge* (`docs/ai/architecture/`)
  - *Architecture Decisions* (`docs/ai/decisions/`)
  - *Temporary Task Context* (conversation/scratch only — do NOT commit)
  - *Historical Findings* (superseded ADRs / verified-closed debt entries)
  - *Unverified Assumptions* (must be labeled **`Hypothesis`** until verified against code or empirical measurement)
- **No silent promotion:** Never promote an unverified hypothesis or static suspicion into `PROJECT_OVERVIEW.md`, an `Accepted` ADR, or a `Confirmed (measured)` performance report.
- **Standard formats:**
  - Use `docs/ai/context/FINDING_SCHEMA.md` for all review, security, performance, architecture, and debt findings.
  - Use `docs/ai/context/HANDOFF_TEMPLATE.md` when handing work between the 11 governance roles or across sessions (include lifecycle status and published GitHub refs).
- **Conflict resolution:** When two governance specialists disagree (e.g., Performance suggests caching vs. Security flags stale authz state), the Engineering Orchestrator surfaces the trade-off explicitly, checks ADRs, and records the decision in the review/ADR/issue — escalating business/risk decisions to humans.
- **Governance-only collaboration:** Only Engineering Orchestrator (for `docs/ai/` & governance maintenance) and GitHub Coordinator (for `gh` publishing) perform writes. All other 9 specialist roles are strictly read-only (`enable_write_tools: false`).
- **Single source of truth:** Link to canonical docs instead of duplicating facts across rules, skills, and READMEs. Keep always-on rules compact so they remain comfortably within Antigravity's `20,000`-token rules budget.
