---
name: workflow-architecture-review
description: >-
  Executes the Architecture Review governance workflow (Architecture Assessment -> Trade-off Analysis ->
  ADR Proposal -> Follow-up Issues). Invoke with /workflow-architecture-review.
---

# Workflow: Architecture Review

## Purpose
Evaluate service boundaries, contracts, dependencies, scalability, resource utilization, and Docker/CI topology parity — documenting trade-offs in `Proposed` ADRs and publishing follow-up GitHub Issues without modifying application code.

## Invocation
- Slash command: `/workflow-architecture-review`
- Natural language: "Review architecture of cross-service flow X / propose ADR for Y."

## Activation & Negative Conditions
- **Use when:** Evaluating boundary changes, `shared/*` coupling, REST/gRPC/Kafka evolution, scalability limits, or significant design choices.
- **Do not use when:** Asked to refactor code directly or review minor single-class formatting edits.

## Lifecycle Alignment
Advances architectural proposals through **`PROPOSED → DISCUSSION → ACCEPTED`** (with human approval of ADRs) before human implementation. Full lifecycle: `PROPOSED → DISCUSSION → ACCEPTED → IMPLEMENTED → VERIFIED`.

## Specialist Routing
- Primary: **Architecture Reviewer** (`docs/ai/agents/architecture-reviewer.md`)
- Conditional: **Performance Reviewer** (scalability & resource utilization), **Security Reviewer** (trust boundaries / authz topology)
- Publishing: **GitHub Coordinator** (`docs/ai/agents/github-coordinator.md`)

## Step-by-Step Procedure
1. **Architecture assessment:** Inspect actual modules, `api-gateway` routes, `.proto` contracts, Kafka topology, Docker/CI parity, and existing ADRs (`docs/ai/decisions/`).
2. **Scalability & dependency review:** Evaluate horizontal/vertical scaling limits, database bottlenecks, failure isolation, coupling, and `odc-parent` dependencies.
3. **Trade-off analysis:** Compare incremental alternatives (including Do Nothing / Status Quo) grounded in actual `odc-server` constraints — reject unjustified DDD/CQRS/Clean Architecture rewrites.
4. **ADR proposal:** Draft a `Proposed` ADR using `docs/ai/decisions/ADR_TEMPLATE.md` (never silently overwrite an `Accepted` ADR). Publish governance-only PR if persisting the ADR.
5. **Follow-up issues:** Run open+closed duplicate search and publish 10-field follow-up GitHub Issues (`github-governance-publishing`) for approved/recommended architecture tasks.

## Quality Gate & Expected Output
Satisfy **Architecture Review** gate in `docs/ai/architecture/QUALITY_GATES_AND_DOD.md`. Return findings, trade-off matrix, `Proposed` ADR draft/link, and published issue URLs.

## Stop Conditions
- Do NOT modify application code, `.proto` files, or Docker/CI configs. Never mark an ADR `Accepted` without human decision.

## Related Skills
- `architecture-review`, `api-contract-review`, `dependency-analysis`, `documentation-maintenance`, `github-governance-publishing`
