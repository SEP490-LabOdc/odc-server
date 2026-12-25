# Architecture Decision Records (ADRs)

ADRs record significant architectural choices for `SEP490-LabOdc/odc-server` so future sessions and developers understand **why** decisions were made without re-litigating them.

## Governance Rules

1. **Consult before proposing:** Agents must check this index before proposing service boundary changes, shared-lib changes, security model changes, migration tooling, or new architectural patterns.
2. **Never overwrite silently:** Once an ADR is `Accepted`, do not alter its decision in place. Create a new ADR and update the old ADR's status to `Superseded by ADR-XXXX`.
3. **Numbering:** Sequential 4-digit IDs (`ADR-0001`, `ADR-0002`, ...) with lowercase hyphenated titles.
4. **Template:** Use [ADR_TEMPLATE.md](ADR_TEMPLATE.md) with the metadata header + all 7 required sections.

## Status Lifecycle

`Proposed` → `Accepted` → (`Deprecated` | `Superseded by ADR-XXXX`)

(A rejected proposal is marked `Rejected` and kept for historical context.)

## ADR Index

| ID | Title | Status | Date | Summary |
| :--- | :--- | :--- | :--- | :--- |
| [ADR-0001](ADR-0001-ai-agent-engineering-architecture.md) | AI Agent Engineering Architecture (Antigravity Native Setup) | `Superseded by ADR-0002` | 2026-12-25 | Adopt `.agents/` + `AGENTS.md` + Skills-based workflows + `.agents/hooks.json` (native layout retained; implementation model superseded) |
| [ADR-0002](ADR-0002-ai-engineering-governance-assistant.md) | AI Engineering Governance Assistant & Performance Engineering | `Accepted` | 2026-12-25 | Governance-only operating model, 11 roles, 18 core + 9 workflow skills, autonomous GitHub governance publishing, hook allowlist enforcement, 6-type perf testing governance |
