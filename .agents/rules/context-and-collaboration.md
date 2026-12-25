---
description: Context management, knowledge lifecycle, handoff format, and multi-agent collaboration rules.
---

# Context & Collaboration Rules

- **Progressive loading:** Follow the 8-step loading protocol in `AGENTS.md` and `docs/ai/context/CONTEXT_ENGINEERING_GUIDE.md`. Do not read the full repository when a task targets one module.
- **Knowledge lifecycle:** Respect the 5 categories defined in `docs/ai/context/KNOWLEDGE_LIFECYCLE.md`:
  - *Stable Project Knowledge* (`docs/ai/architecture/`)
  - *Architecture Decisions* (`docs/ai/decisions/`)
  - *Temporary Task Context* (conversation/scratch only — do NOT commit)
  - *Historical Findings* (archived ADRs / closed debt entries)
  - *Unverified Assumptions* (must be labeled `Hypothesis` until verified against code/runtime)
- **No silent promotion:** Never promote an unverified hypothesis or temporary observation into `PROJECT_OVERVIEW.md` or an `Accepted` ADR without repository evidence.
- **Standard formats:**
  - Use `docs/ai/context/FINDING_SCHEMA.md` for technical, security, performance, and debt findings.
  - Use `docs/ai/context/HANDOFF_TEMPLATE.md` when handing work between specialist agents or across sessions.
- **Conflict resolution:** When two specialist recommendations conflict (e.g., Performance suggests caching vs. Security flags stale authz state), the Orchestrator surfaces the trade-off explicitly, checks existing ADRs, and decides — or asks the user if business/risk tolerance is involved.
- **Single source of truth:** Link to canonical docs instead of duplicating facts across rules, skills, and READMEs. Keep always-on rules compact so they remain comfortably within Antigravity's 20,000-token rules budget.
