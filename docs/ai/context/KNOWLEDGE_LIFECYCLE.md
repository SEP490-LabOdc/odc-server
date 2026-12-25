# Knowledge Lifecycle Policy

Purpose: Prevent temporary observations, unverified assumptions, and stale docs from polluting permanent project knowledge.

## 1. Five Knowledge Categories

| Category | Canonical Location | Examples | Mutability |
| :--- | :--- | :--- | :--- |
| **Stable Project Knowledge** | `docs/ai/architecture/*.md`, `AGENTS.md` | Tech stack, module inventory, verified invariants, conventions | Updated only after verified repo change |
| **Architecture Decisions** | `docs/ai/decisions/ADR-NNNN-*.md` | Pattern choices, platform setup, contract evolution decisions | Immutable once `Accepted`; superseded via new ADR |
| **Temporary Task Context** | Conversation memory / session scratch (untracked) | In-progress diffs, partial grep outputs, draft plans, debug notes | Ephemeral; never committed to repo |
| **Historical Findings** | Closed items in `TECH_DEBT_REGISTER.md`, superseded ADRs | Resolved bugs, completed refactors, retired decisions | Read-only audit trail with date & resolution |
| **Unverified Assumptions** | Inline labeled **`Hypothesis`** (never in `PROJECT_OVERVIEW.md`) | Suspected N+1 queries, assumed client callers, unmeasured perf risks | Must be verified or invalidated before promotion |

## 2. Lifecycle Transitions

```text
Observation / Hypothesis (static analysis or unmeasured risk)
   │  (verify with code evidence, test output, or empirical measurement)
   ▼
Confirmed Finding (FINDING_SCHEMA.md — PROPOSED)
   ├── Architectural choice? ──► Proposed ADR ──(human approval)──► Accepted ADR ──► Superseded ADR
   ├── Actionable bug / security / perf / debt? ──► GitHub Issue (PROPOSED → DISCUSSION → ACCEPTED)
   │                                                   └──(human)──► IMPLEMENTED ──(AI verifies/retests)──► VERIFIED
   └── Governance / verified fact change? ──► Update docs/ai/architecture/*.md (+ validate-architecture.sh)
```

> **Empirical performance rule:** Never promote unmeasured latency, throughput, or memory claims into `Confirmed (measured)` findings or baseline documentation. Planned-only tests remain `Not executed`.

## 3. Rules to Prevent Drift & Hallucination

1. **Create:** Label new findings as `Confirmed` only with exact file path + code evidence (or executed test/measurement). Otherwise label `Hypothesis`.
2. **Update:** Whenever a PR adds/removes a module, port, DB, route, `.proto`, role, or CI job, update `PROJECT_OVERVIEW.md` / `DOCUMENTED_VS_ACTUAL.md` in the same task.
3. **Archive / Supersede:** Never delete an `Accepted` ADR or silently rewrite its decision. Mark it `Superseded by ADR-XXXX` and link the replacement.
4. **Invalidate:** If code verification disproves a `Hypothesis`, drop it or record the disproof in the task summary / debt note — never leave disproved claims standing.
5. **Re-verify:** If documentation conflicts with actual code, **code wins** for "Actual Implemented" facts; log the discrepancy instead of trusting stale prose.
