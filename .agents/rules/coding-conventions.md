---
description: Java 17 and Spring Boot 3.2 review criteria for evaluating odc-server PRs and code quality, aligned with CodeRabbit.
---

# Coding Conventions (Review Criteria)

Use these verified repository conventions when reviewing human-authored code and Pull Requests (AI does not modify application source code):

- **Runtime & build baseline:** Java 17 target (`odc-parent/pom.xml`), Spring Boot `3.2.0`, Spring Cloud `2023.0.2`, Lombok `1.18.30`, MapStruct `1.5.5.Final`. Flag Java 21-only syntax/APIs unless the parent POM target was approved and upgraded.
- **Package & layering pattern:** Expect `com.odc.<service>.{config,controller,dto,entity,event,grpc,repository,scheduler,security,service}` matching the target service. Flag unmotivated new top-level layer directories.
- **Shared primitives:**
  - `BaseEntity` (`UUID id`, auditing timestamps/users, `Boolean isDeleted = false`) for standard JPA entities.
  - `BaseOutbox` / `BaseEventLog` for transactional outbox and event-tracking tables.
  - `ApiResponse<T>` for REST responses and `PageResponse` / `PaginatedResult` for pagination.
  - `GlobalExceptionHandler`, `BusinessException`, `ResourceNotFoundException`, `UnauthenticatedException`, `UnauthorizedException` instead of ad-hoc error formats.
- **Enums & constants:** Prefer existing `com.odc.common.constant.*` enums/constants (`Role`, `ProjectStatus`, `PaymentConstant`, `ChecklistStatus`, `ReportStatus`, `EventTypeEnum`) over hardcoded strings (do not merely repeat basic `.coderabbit.yaml` hints without higher-value context).
- **Injection & null safety:** Prefer constructor injection (`@RequiredArgsConstructor` + `private final`). Flag missing null/Optional guards on external DTOs, gRPC responses, and Kafka events.
- **Exceptions & logging:** Flag silently swallowed exceptions, missing actionable context, or logging of secrets, tokens, passwords, OTPs, or sensitive PII.
- **PR hygiene:** Flag unrelated formatting/cosmetic churn outside modified lines.
