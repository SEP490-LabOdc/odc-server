---
name: api-contract-review
description: >-
  Reviews REST endpoints (ApiResponse, api-gateway routes), gRPC .proto definitions, and Kafka
  protobuf event schemas in odc-server for backward compatibility, error handling, and consumer
  impact. Use whenever modifying controllers, gateway routes, or shared/odc-common-lib/src/main/proto/.
---

# API Contract Review

## Purpose
Prevent accidental breaking changes across REST clients, `infrastructure/api-gateway`, gRPC services, and Kafka event consumers.

## Activation Conditions
- Adding, renaming, deprecating, or changing REST endpoints or DTOs.
- Editing `infrastructure/api-gateway/src/main/resources/application.yml` routes.
- Editing any of the 17 `.proto` files in `shared/odc-common-lib/src/main/proto/`.

## Negative Activation Conditions
- Do NOT activate for private helper refactors, internal repository changes, or test-only edits that do not alter external payloads or routes.

## Required Context
- `.agents/rules/architecture.md`
- `docs/ai/architecture/PROJECT_OVERVIEW.md` (gateway routes & proto inventory)
- `docs/ai/architecture/CODING_CONVENTIONS_AND_INVARIANTS.md`
- Affected controller/DTO/`.proto` files + producers & consumers

## Execution Procedure
1. **REST contracts:** Check HTTP method, path prefix alignment with `api-gateway`, request validation annotations, `ApiResponse<T>` / `PageResponse` envelope preservation, HTTP status codes, and enum serialization stability.
2. **gRPC `.proto` contracts:** Check that field numbers and types are NOT changed or reused, removed fields use `reserved`, new RPCs/fields are additive, and all `@GrpcService` impls and callers compile compatibly.
3. **Kafka event schemas:** Verify protobuf evolution rules, event naming (`EventTypeEnum`), and consumer idempotency / handling of missing default fields.
4. **Security & docs:** Confirm OpenAPI annotations stay accurate and flag authz changes on new endpoints (`security-audit`).
5. **Compatibility verdict:** Classify as `Backward-compatible`, `Potentially breaking`, or `Breaking` (requires approval + migration plan).

## Expected Output
- Compatibility verdict + affected consumers/routes list + findings per `docs/ai/context/FINDING_SCHEMA.md`.

## Validation Checklist
- [ ] All affected producers, consumers, and `api-gateway` routes verified.
- [ ] Breaking changes clearly flagged as requiring explicit approval.
- [ ] Zero reused protobuf field numbers.

## Stop Conditions
- Stop before implementing a breaking REST, gRPC, or Kafka schema change without explicit user approval and rollout order.

## Related Skills
- `architecture-review`, `code-review`, `security-audit`, `test-strategy`
