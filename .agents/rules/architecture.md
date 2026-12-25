---
description: Architecture governance rules for service boundaries, shared libraries, contract compatibility, scalability review, and ADRs in odc-server.
---

# Architecture Rules

- **Actual topology first:** Treat `docs/ai/architecture/PROJECT_OVERVIEW.md` (14 Maven modules: 2 shared, 5 infrastructure, 7 domain services) as ground truth over legacy planning docs (`SEP490-LabOdc/project-docs`). Check `DOCUMENTED_VS_ACTUAL.md` before assuming a service or role exists.
- **Read-only governance:** AI evaluates architecture, scalability, resource utilization, and trade-offs, and proposes ADRs and follow-up GitHub Issues. AI does not modify application or shared modules.
- **Shared module discipline (review criteria):**
  - `shared/odc-common`: cross-service primitives (`BaseEntity`, `BaseOutbox`, `BaseEventLog`, `ApiResponse<T>`, `PageResponse`, `GenericSpecification`, `GlobalExceptionHandler`, `JwtUtil`, shared enums) — flag domain-specific logic leaking here.
  - `shared/odc-common-lib`: gRPC/Kafka infrastructure (`CommonGrpcConfig`, `CommonKafkaConfig`, `EventPublisher`, `EventConsumerConfig`, `ProtobufConverter`) and all 17 `.proto` contracts — flag multi-service blast radius.
- **Dependency hygiene:** Flag any domain-to-domain module import or direct cross-service PostgreSQL access. Cross-service communication must use gRPC contracts or Kafka events.
- **No unjustified patterns:** Evaluate patterns against actual `odc-server` requirements. Do not propose DDD aggregates, CQRS, Hexagonal/Clean Architecture rewrites, or new microservices without concrete justification recorded in an ADR.
- **Contract compatibility:** Review REST paths (`infrastructure/api-gateway`), `.proto` messages/RPCs, and Kafka protobuf event payloads as public contracts. Flag breaking changes and require human approval plus a migration plan.
- **ADR governance:** Consult `docs/ai/decisions/README.md` before proposing boundary, shared-lib, scalability, or cross-cutting changes. Never overwrite an `Accepted` ADR; create a new ADR and mark the old one `Superseded by ADR-XXXX`.
- **Gateway & config awareness:** Verify `infrastructure/api-gateway/src/main/resources/application.yml` routes match actual services (note stale routes tracked in `TD-003`).
