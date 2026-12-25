# Coding Conventions & Business Invariants

> **Knowledge Category:** Stable Project Knowledge (derived from actual `odc-server` source code).

## 1. Verified Conventions

### Module & Package Structure
- Parent groupId: `com.odc`, root packages: `com.odc.<service-compact-name>` (e.g., `com.odc.userservice`, `com.odc.projectservice`, `com.odc.paymentservice`, `com.odc.common`, `com.odc.commonlib`).
- Standard subpackages observed across services:
  - `config`, `controller`, `dto`, `entity`, `event`, `grpc`, `repository`, `scheduler`, `security`, `service` (plus `specification`/`util`/`constant`/`exception` where needed).
- Service implementation naming pattern: `<Domain>Service` interface (where used) + `<Domain>ServiceImpl`.
- gRPC server naming pattern: `*GrpcImpl` / `*GrpcServiceImpl` annotated with `@GrpcService`.
- Kafka handler naming pattern: `*Handler` / `*EventHandler`.

### Shared Primitives (`shared/odc-common`)
| Class / Package | Role | Key Detail |
| :--- | :--- | :--- |
| `com.odc.common.entity.BaseEntity` | JPA mapped superclass | `UUID id` (`GenerationType.UUID`), `createdAt`, `updatedAt`, `createdBy`, `updatedBy`, `Boolean isDeleted = false` |
| `com.odc.common.entity.BaseOutbox` | Transactional outbox base | Shared foundation for reliable event publishing |
| `com.odc.common.entity.BaseEventLog` | Event audit / idempotency base | Shared foundation for event tracking |
| `com.odc.common.dto.ApiResponse<T>` | Standard REST envelope | `success`, `message`, `data`, `errorCode`, `timestamp` + static `success()` / `error()` factories |
| `com.odc.common.dto.PageResponse` / `PaginatedResult` | Pagination wrappers | Standardized paginated responses |
| `com.odc.common.specification.GenericSpecification` | Dynamic JPA filtering | Consumed with `SearchRequest`, `FilterRequest`, `SortRequest`, `Operator` |
| `com.odc.common.exception.*` | Error handling | `GlobalExceptionHandler`, `BusinessException`, `ResourceNotFoundException`, `UnauthenticatedException`, `UnauthorizedException`, `CustomAccessDeniedHandler`, `CustomAuthenticationEntryPoint` |
| `com.odc.common.constant.*` | Domain enums & constants | `Role`, `Status`, `ProjectStatus`, `ProjectMilestoneStatus`, `ProjectApplicationStatus`, `ProjectClosureStatus`, `ChecklistStatus`, `ChecklistItemStatus`, `ReportStatus`, `ReportType`, `UpdateRequestStatus`, `UpdateRequestType`, `MilestoneExtensionRequestStatus`, `PaymentConstant`, `EventTypeEnum`, `ApiConstants`, `Constants` |
| `com.odc.common.util.*` | Utilities | `JwtUtil`, `DateTimeUtil`, `JsonUtil`, `EnumUtil`, `StringUtil`, `BankInfoUtil` |

### Shared RPC / Messaging Primitives (`shared/odc-common-lib`)
- `CommonGrpcConfig`, `CommonKafkaConfig`, `EventPublisher`, `EventConsumerConfig`, `EventHandler`, `ProtobufConverter`.
- All `.proto` definitions live in `shared/odc-common-lib/src/main/proto/{contracts,event_models}/`.

### Security Pattern
- `api-gateway` uses reactive WebFlux security (`JwtAuthenticationManager`, `SecurityContextRepository`, custom entry point & access denied handler).
- Downstream servlet services each currently maintain a local `security/JwtAuthenticationFilter.java` (9 copies total; tracked for future consolidation evaluation in `TD-005`).
- `notification-service` additionally enforces WebSocket auth via `AuthHandshakeInterceptor` and `AuthChannelInterceptor`.

## 2. Critical Business & Technical Invariants (Protect on Every Change)

1. **UUID Primary Keys & Soft Deletes:** Entities extending `BaseEntity` use `UUID` IDs and `isDeleted` flags. Do not switch ID strategies or bypass soft-delete filtering without explicit approval.
2. **Canonical Roles:** Authorization checks must align with `com.odc.common.constant.Role` (`SYSTEM_ADMIN`, `LAB_ADMIN`, `SUPERVISOR`, `USER`, `COMPANY`, `MENTOR`, `TALENT`, `SYSTEM`).
3. **Standard API Envelope:** Controllers returning `ApiResponse<T>` must preserve its field names (`success`, `message`, `data`, `errorCode`, `timestamp`) so frontend/mobile clients do not break.
4. **Database-per-Service Isolation:** Services own their respective PostgreSQL databases (`user_db`, `company_db`, `checklist_db`, `project_db`, `notification_db`, `payment_db`, `operation_db`, `file_db`). No cross-service table joins or shared writes.
5. **Financial Integrity (`payment-service`):** Wallet balances, disbursement flows, withdrawal approvals, fee distributions (`DynamicFeeDistributionScheduler`), and PayOS webhook callbacks require transactional safety, idempotency, and strict authorization checks.
6. **Transactional Outbox Reliability:** Changes to `BaseOutbox`, `PaymentOutBoxScheduler`, `ProjectOutBoxScheduler`, or `OperationOutboxScheduler` must preserve at-least-once delivery semantics and consumer idempotency.
7. **Contract Stability:** Changes to `shared/odc-common-lib/src/main/proto/**` require backward-compatible field numbering (never reuse or repurpose deleted field numbers) and coordinated checks across all gRPC/Kafka producers and consumers.
