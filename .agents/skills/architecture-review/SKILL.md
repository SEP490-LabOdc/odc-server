---
name: architecture-review
description: >-
  Evaluates service boundaries, module coupling, shared-library discipline, communication patterns,
  and ADR alignment in odc-server. Use when reviewing structural changes, cross-service designs,
  or proposing architectural improvements.
---

# Architecture Review

## Purpose
Ensure `odc-server` remains maintainable and properly bounded without introducing unnecessary architectural complexity.

## Activation Conditions
- Reviewing changes affecting service boundaries, `shared/odc-common`, or `shared/odc-common-lib`.
- Evaluating new services, cross-service workflows, or major refactoring proposals.
- Checking compliance with existing ADRs (`docs/ai/decisions/`).

## Negative Activation Conditions
- Do NOT activate for minor bug fixes, cosmetic edits, or single-class helper refactors inside one module with no boundary impact.

## Required Context
- `.agents/rules/architecture.md`
- `docs/ai/architecture/PROJECT_OVERVIEW.md`
- `docs/ai/architecture/CODING_CONVENTIONS_AND_INVARIANTS.md`
- Relevant ADRs in `docs/ai/decisions/`
- `docs/ai/context/FINDING_SCHEMA.md`

## Execution Procedure
1. Verify actual affected modules and callers (check `api-gateway` routes, gRPC clients/servers, Kafka producers/consumers).
2. Check dependency rules: no domain-service-to-domain-service imports, no shared PostgreSQL DB access, no domain-specific logic leaking into `odc-common`.
3. Evaluate coupling, cohesion, failure isolation, and transactional/outbox boundaries.
4. Consult existing ADRs; flag any conflict or unrecorded significant decision.
5. Challenge unjustified patterns (do NOT recommend DDD, CQRS, Hexagonal, or extra microservices unless tied to a concrete problem in `odc-server`).
6. Produce incremental, reversible improvement options and draft a `Proposed` ADR outline if warranted.

## Expected Output
- Architecture findings formatted per `docs/ai/context/FINDING_SCHEMA.md`.
- Coupling/dependency impact summary.
- Optional `Proposed` ADR draft using `docs/ai/decisions/ADR_TEMPLATE.md` + handoff block (`HANDOFF_TEMPLATE.md`).

## Validation Checklist
- [ ] All claims grounded in actual `odc-server` files and contracts.
- [ ] Existing ADRs consulted and cited.
- [ ] Proposed patterns justified by actual requirements and trade-offs.

## Stop Conditions
- Stop before endorsing breaking cross-service contract changes or service splits without explicit user decision/ADR.

## Related Skills
- `repository-analysis`, `api-contract-review`, `dependency-analysis`, `refactoring-planning`
