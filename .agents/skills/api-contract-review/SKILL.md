---
name: api-contract-review
description: >-
  Reviews REST endpoints (ApiResponse, api-gateway routes), gRPC .proto definitions, and Kafka
  protobuf event schemas in odc-server for backward compatibility, error handling, and consumer
  impact without modifying application code.
---

# API Contract Review

## Purpose
Prevent accidental breaking changes across REST clients, `infrastructure/api-gateway`, gRPC services, and Kafka event consumers through read-only governance review.

## Activation Conditions
- Reviewing proposed or modified REST endpoints, DTOs, or OpenAPI contracts.
- Reviewing changes to `infrastructure/api-gateway/src/main/resources/application.yml` routes.
- Reviewing any of the 17 `.proto` files in `shared/odc-common-lib/src/main/proto/`.

## Negative Activation Conditions
- Do NOT activate for private helper changes, internal repository logic, or documentation-only edits that do not alter external payloads or routes.
- Do NOT edit controllers, DTOs, routes, or `.proto` files directly.

## Required Context
- `.agents/rules/architecture.md` and `.agents/rules/governance-boundaries.md`
- `docs/ai/architecture/PROJECT_OVERVIEW.md` (gateway routes & proto inventory)
- `docs/ai/architecture/CODING_CONVENTIONS_AND_INVARIANTS.md`
- Affected controller/DTO/`.proto` files + producers & consumers (read-only)

## Execution Procedure
1. **REST contracts:** Check HTTP method, path prefix alignment with `api-gateway`, request validation annotations, `ApiResponse<T>` / `PageResponse` envelope preservation, HTTP status codes, and enum serialization stability.
2. **gRPC `.proto` contracts:** Check that field numbers and types are NOT changed or reused, removed fields use `reserved`, new RPCs/fields are additive, and all `@GrpcService` impls and callers remain compatible.
3. **Kafka event schemas:** Verify protobuf evolution rules, event naming (`EventTypeEnum`), and consumer idempotency / handling of missing default fields.
4. **Security & docs:** Confirm OpenAPI annotations stay accurate and escalate authz changes on endpoints to `security-audit`.
5. **Compatibility verdict:** Classify as `Backward-compatible`, `Potentially breaking`, or `Breaking` (requires human approval + migration plan + follow-up GitHub Issue).

## Expected Output
- Compatibility verdict + affected consumers/routes list + findings per `docs/ai/context/FINDING_SCHEMA.md` + follow-up GitHub Issue candidates if needed.

## Validation Checklist
- [ ] All affected producers, consumers, and `api-gateway` routes verified.
- [ ] Breaking changes clearly flagged as requiring human approval and migration plan.
- [ ] Zero reused protobuf field numbers; zero application files modified.

## Stop Conditions
- Stop before endorsing a breaking REST, gRPC, or Kafka schema change without an explicit human decision and rollout plan.

## Related Skills
- `architecture-review`, `code-review`, `security-audit`, `github-governance-publishing`
