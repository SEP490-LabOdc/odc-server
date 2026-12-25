---
description: Java 17 and Spring Boot 3.2 coding conventions verified in odc-server, aligned with existing CodeRabbit checks.
---

# Coding Conventions

- **Runtime & Build:** Target Java 17 (`odc-parent/pom.xml`) with Spring Boot `3.2.0`, Spring Cloud `2023.0.2`, Lombok `1.18.30`, and MapStruct `1.5.5.Final`. Do not introduce Java 21-only syntax or APIs unless the parent POM target is upgraded via an approved decision.
- **Package & layering pattern:** Follow `com.odc.<service>.{config,controller,dto,entity,event,grpc,repository,scheduler,security,service}` as used by the service you are modifying. Do not invent new top-level layer directories without justification.
- **Shared primitives:**
  - Extend `BaseEntity` (`UUID id`, auditing timestamps/users, `Boolean isDeleted = false`) for standard JPA entities.
  - Extend `BaseOutbox` / `BaseEventLog` for transactional outbox and event-tracking tables.
  - Wrap REST controller responses in `ApiResponse<T>` and paginated results in `PageResponse` / `PaginatedResult`.
  - Reuse `GlobalExceptionHandler`, `BusinessException`, `ResourceNotFoundException`, `UnauthenticatedException`, and `UnauthorizedException` rather than creating ad-hoc error formats.
- **Enums & constants:** Use existing enums/constants in `com.odc.common.constant.*` (e.g., `Role`, `ProjectStatus`, `PaymentConstant`, `ChecklistStatus`, `ReportStatus`, `EventTypeEnum`) instead of hardcoded strings (aligned with `.coderabbit.yaml`).
- **Injection & null safety:** Prefer constructor injection (e.g., Lombok `@RequiredArgsConstructor` with `private final` fields). Guard against null inputs/optional values on external DTOs, gRPC responses, and Kafka events.
- **Exceptions & logging:** Never swallow exceptions silently. Log actionable context without logging secrets, tokens, passwords, OTPs, or sensitive PII.
- **Scope discipline:** Keep formatting and cosmetic edits scoped to lines you actually modify; avoid repo-wide reformatting diffs.
