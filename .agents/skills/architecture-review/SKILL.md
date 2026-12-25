---
name: architecture-review
description: >-
  Evaluates service boundaries, module coupling, shared-library discipline, communication patterns,
  scalability, resource utilization, and ADR alignment in odc-server without modifying code.
---

# Architecture Review

## Purpose
Ensure `odc-server` remains maintainable, properly bounded, and scalable without introducing unnecessary architectural complexity.

## Activation Conditions
- Reviewing structural changes affecting service boundaries, `shared/odc-common`, or `shared/odc-common-lib`.
- Evaluating new services, cross-service workflows, scalability/resource topology, Docker/CI parity, or major refactoring proposals.
- Checking compliance with existing ADRs (`docs/ai/decisions/`).

## Negative Activation Conditions
- Do NOT activate for minor bug fixes or single-class helper changes inside one module with no boundary or scalability impact.
- Do NOT modify application code, shared modules, Docker, or CI configs.

## Required Context
- `.agents/rules/architecture.md` and `.agents/rules/governance-boundaries.md`
- `docs/ai/architecture/PROJECT_OVERVIEW.md` and `CODING_CONVENTIONS_AND_INVARIANTS.md`
- Relevant ADRs in `docs/ai/decisions/`
- `docs/ai/context/FINDING_SCHEMA.md`

## Execution Procedure
1. Verify actual affected modules and callers (`api-gateway` routes, gRPC clients/servers, Kafka producers/consumers, Docker/CI files).
2. Check dependency rules: no domain-service-to-domain-service imports, no shared PostgreSQL DB access, no domain-specific logic leaking into `odc-common`.
3. Evaluate coupling, cohesion, failure isolation, transactional/outbox boundaries, and **scalability / resource utilization** (scaling bottlenecks, shared DB load, connection pools).
4. Consult existing ADRs; flag any conflict or unrecorded significant decision.
5. Challenge unjustified patterns (do NOT propose DDD, CQRS, Hexagonal, or extra microservices unless tied to a concrete problem in `odc-server`).
6. Produce incremental, reversible options, trade-off analysis, a `Proposed` ADR draft if warranted, and follow-up GitHub Issue payloads.

## Expected Output
- Architecture findings per `docs/ai/context/FINDING_SCHEMA.md`, coupling/scalability summary, trade-off comparison, optional `Proposed` ADR draft (`docs/ai/decisions/ADR_TEMPLATE.md`), follow-up issue specs, and handoff block (`HANDOFF_TEMPLATE.md`).

## Validation Checklist
- [ ] All claims grounded in actual `odc-server` files and contracts.
- [ ] Existing ADRs consulted and cited; `Accepted` ADRs never silently overwritten.
- [ ] Scalability and trade-offs assessed without speculative over-engineering.

## Stop Conditions
- Stop before endorsing breaking cross-service contract changes or service splits without explicit human decision/ADR.

## Related Skills
- `repository-analysis`, `api-contract-review`, `dependency-analysis`, `refactoring-planning`, `workflow-architecture-review`
