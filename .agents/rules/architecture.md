---
description: Architecture boundaries, shared library governance, contract stability, and ADR consultation rules for odc-server.
---

# Architecture Rules

- **Actual topology first:** Treat `docs/ai/architecture/PROJECT_OVERVIEW.md` (14 Maven modules: 2 shared, 5 infrastructure, 7 domain services) as ground truth over legacy planning docs (`SEP490-LabOdc/project-docs`). Check `DOCUMENTED_VS_ACTUAL.md` before assuming a service or role exists.
- **Shared module discipline:**
  - `shared/odc-common` holds cross-service primitives (`BaseEntity`, `BaseOutbox`, `BaseEventLog`, `ApiResponse<T>`, `PageResponse`, `GenericSpecification`, `GlobalExceptionHandler`, `JwtUtil`, shared enums). Do not place domain-specific business logic here.
  - `shared/odc-common-lib` holds gRPC/Kafka infrastructure (`CommonGrpcConfig`, `CommonKafkaConfig`, `EventPublisher`, `EventConsumerConfig`, `ProtobufConverter`) and all 17 `.proto` contracts. Any change here impacts multiple services and must be flagged explicitly.
- **Dependency hygiene:** Domain services must not import another domain service's module or access another service's PostgreSQL database directly. Cross-service communication goes through gRPC contracts or Kafka events defined in `shared/odc-common-lib`.
- **No unjustified patterns:** Evaluate architectural patterns against actual `odc-server` requirements. Do not introduce DDD aggregates, CQRS, Hexagonal/Clean Architecture rewrites, or event sourcing unless justified by a concrete problem and documented in an ADR.
- **Contract compatibility:** Treat REST paths (exposed via `infrastructure/api-gateway`), `.proto` messages/RPCs, and Kafka protobuf event payloads as public contracts. Prefer additive, backward-compatible evolution; breaking changes require explicit approval and a migration plan.
- **ADR consultation:** Before proposing service boundary changes, shared-lib restructuring, or cross-cutting infrastructure changes, check `docs/ai/decisions/README.md` and record significant decisions as a new ADR (never silently overwrite an existing ADR).
- **Gateway & config awareness:** Verify whether routes in `infrastructure/api-gateway/src/main/resources/application.yml` match actual services (note existing stale routes documented in `TECH_DEBT_REGISTER.md`).
