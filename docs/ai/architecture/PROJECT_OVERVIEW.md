# Project Overview — `SEP490-LabOdc/odc-server`

> **Knowledge Category:** Stable Project Knowledge (verified directly against repository files on 2026-12-25). Re-verify when modules, ports, contracts, or dependencies change.

## 1. Technology Stack

| Layer | Technology / Version (from `odc-parent/pom.xml` & configs) |
| :--- | :--- |
| Language / Target | Java 17 (`<java.version>17</java.version>`; Dockerfiles build/run on Eclipse Temurin 17) |
| Framework | Spring Boot `3.2.0`, Spring Cloud `2023.0.2`, Spring Security `6.2.0` |
| Build System | Apache Maven multi-module (`odc-parent/pom.xml`, parent `com.odc:odc-parent:1.0.0`) |
| Persistence | PostgreSQL (`42.7.1`), Spring Data JPA / Hibernate (`hibernate-types-60:2.21.1`) |
| Caching / State | Spring Data Redis (Lettuce in `api-gateway`; `redis.clients:jedis:4.4.6` managed in `odc-parent`) |
| Messaging | Apache Kafka (`3.6.0`, `spring-kafka:3.1.0`) + Protobuf events + transactional Outbox schedulers |
| Synchronous RPC | gRPC (`net.devh` `3.1.0.RELEASE`, `io.grpc:1.59.0`, Protobuf `3.21.7`) |
| Gateway / Discovery | Spring Cloud Gateway (WebFlux), Netflix Eureka, Spring Cloud Config Server, Resilience4j |
| Mapping / Boilerplate | MapStruct `1.5.5.Final`, Lombok `1.18.30`, Jakarta Validation `3.0.2`, `jjwt:0.12.3` |
| API Docs | SpringDoc OpenAPI `2.3.0` (WebMVC / WebFlux UI) |
| External Integrations | PayOS Java SDK (`payment-service`), Firebase Admin (`notification-service`), AWS S3 SDK (`file-service`), SMTP Mail (`email-service`; `notification-service` declares an unused `spring-boot-starter-mail` dependency), WebSocket (`notification-service`), Google Gemini API (`project-service`), Google OAuth ID-token verification (`user-service`) |
| Observability / Runtime | Spring Boot Actuator, Azure Application Insights Java agent `3.7.5` (in service Dockerfiles), Traefik `v2.9` |
| Testing / Coverage | Surefire `3.2.2`, Failsafe `3.2.2`, JaCoCo `0.8.11` (no active domain test suites yet) |

## 2. Maven Modules Inventory (14 Modules)

All 14 modules are declared in `odc-parent/pom.xml` and inherit parent `com.odc:odc-parent:1.0.0`.

### Shared Libraries (2)

| Module Path | Artifact | Java Files | Test Files | Dockerfile | Key Contents & Responsibility |
| :--- | :--- | ---: | ---: | :---: | :--- |
| `shared/odc-common` | `odc-common` | 45 | 0 | No | `BaseEntity`, `BaseOutbox`, `BaseEventLog`, `ApiResponse<T>`, `PageResponse`, `PaginatedResult`, `SearchRequest`/`FilterRequest`/`SortRequest`, `GenericSpecification`, `GlobalExceptionHandler`, `JwtUtil`, enums (`Role`, `ProjectStatus`, `ChecklistStatus`, `ReportStatus`, `PaymentConstant`, etc.) |
| `shared/odc-common-lib` | `odc-common-lib` | 6 | 0 | No | `CommonGrpcConfig`, `CommonKafkaConfig`, `EventPublisher`, `EventConsumerConfig`, `EventHandler`, `ProtobufConverter`, plus **17 `.proto` files** (`proto/contracts/`: 6 gRPC service contracts + 1 event-only `payment_service.proto`; `proto/event_models/`: 10 Kafka event models) |

### Infrastructure Services (5)

| Module Path | HTTP Port | gRPC Server Port | Database | Java Files | Test Files | Dockerfile | Responsibility |
| :--- | :--- | :--- | :--- | ---: | ---: | :---: | :--- |
| `infrastructure/api-gateway` | `8080` | — | — (Redis) | 14 | 1 (`contextLoads`) | Yes | Reactive Spring Cloud Gateway: routing, JWT auth, rate limiting, circuit breakers, CORS |
| `infrastructure/eureka-server` | `8761` | — | — | 2 | 0 | Yes | Netflix Eureka service registry and discovery |
| `infrastructure/config-server` | `8888` | — | — | 2 | 0 | **No** | Spring Cloud Config Server (`config-repo/` holds 4 YAML files) |
| `infrastructure/email-service` | `8088` | — | — (Redis) | 18 | 1 (`contextLoads`) | Yes | OTP issuance/verification and transactional emails via Kafka handlers + gRPC client |
| `infrastructure/file-service` | `8089` | `9099` | `file_db` | 10 | 1 (`contextLoads`) | Yes | File metadata persistence + AWS S3 storage + gRPC server |

### Domain Services (7)

| Module Path | HTTP Port | gRPC Server Port | Database | Java Files | Test Files | Dockerfile | Key Responsibility |
| :--- | :--- | :--- | :--- | ---: | ---: | :---: | :--- |
| `domain-services/user-service` | `8081` | `9091` | `user_db` | 40 | 1 (`contextLoads`) | Yes | Authentication, registration, Google OAuth, JWT issuance, user profiles, gRPC `UserService` & `RecipientResolverService` |
| `domain-services/company-service` | `8082` | `9192` | `company_db` | 35 | 1 (`contextLoads`) | Yes | Company onboarding, verification, company info updates, gRPC `CompanyService`, Kafka producer/handlers |
| `domain-services/checklist-service` | `8083` | `9093` | `checklist_db` | 25 | 1 (`contextLoads`) | Yes | Checklist templates and company review workflows, gRPC `ChecklistService`, Kafka handler |
| `domain-services/project-service` | `8084` | `9094` | `project_db` | 138 | 1 (`contextLoads`) | Yes | Largest service: projects, skills, applications, documents, members, milestones, reports, templates, AI matching (Gemini), outbox & milestone schedulers |
| `domain-services/notification-service` | `8085` | — | `notification_db` | 38 | 1 (`contextLoads`) | Yes | REST + WebSocket (`/ws`, `/ws-native`) + Firebase push + Redis + Kafka consumer (unused mail starter in POM) |
| `domain-services/payment-service` | `8086` | `9596` (cfg, no `@GrpcService`) | `payment_db` | 68 | 1 (`contextLoads`) | Yes | PayOS integration, wallets, transactions, disbursements, withdrawals, system configs, outbox & fee schedulers |
| `domain-services/operation-service` | `8087` | `9097` (cfg, no `@GrpcService`) | `operation_db` | 17 | 1 (`contextLoads`) | Yes | Update requests and `OperationOutboxScheduler` |

> **Port note:** Service `application.yml` files list both `grpc.server.port` and downstream `grpc.client.*` targets (listed separately in Section 4.1). Always inspect the exact YAML key before changing port bindings.

## 3. API Gateway Route Map (`infrastructure/api-gateway/src/main/resources/application.yml`)

| Path Prefix(es) | Target URI | Status |
| :--- | :--- | :--- |
| `/api/v1/auth/**`, `/api/v1/users/**` | `lb://user-service` | Active (`RequestRateLimiter` on auth, `CircuitBreaker` on users) |
| `/api/v1/companies/**` | `lb://company-service` | Active |
| `/api/v1/checklist-templates/**` | `lb://checklist-service` | Active |
| `/api/v1/projects/**`, `/api/v1/skills/**`, `/api/v1/project-applications/**`, `/api/v1/project-documents/**`, `/api/v1/project-members/**`, `/api/v1/project-milestones/**`, `/api/v1/milestone-members/**`, `/api/v1/system-templates/**`, `/api/v1/reports/**` | `lb://project-service` | Active |
| `/api/v1/notifications/**`, `/api/v1/device-tokens/**`, `/ws/**`, `/ws-native/**` | `lb://notification-service` | Active |
| `/api/v1/payment/**`, `/api/v1/transactions/**`, `/api/v1/wallets/**`, `/api/v1/disbursement/**`, `/api/v1/system-configs/**`, `/api/v1/admin/withdrawal-requests/**`, `/api/v1/system/wallets/**` | `lb://payment-service` | Active |
| `/api/v1/update-requests/**` | `lb://operation-service` | Active |
| `/api/v1/otp/**` | `lb://email-service` | Active |
| `/api/v1/files/**` | `lb://file-service` | Active |
| `/api/v1/businesses/**` | `lb://business-service` | **Stale** (no matching module in `odc-server`; tracked in `TD-003`) |
| `/api/v1/talents/**` | `lb://talent-pool-service` | **Stale** (no matching module in `odc-server`; tracked in `TD-003`) |

## 4. Inter-Service Communication Topology

### 4.1 Protobuf Contracts (`shared/odc-common-lib/src/main/proto/`)
- **gRPC service contracts (6 in `proto/contracts/`):** `checklist_service.proto`, `company_service.proto`, `file_service.proto`, `project_service.proto`, `recipient_resolver_service.proto`, `user_service.proto`.
- **Event-only contract in `proto/contracts/` (1):** `payment_service.proto` (defines only the `DisbursementCompletedEvent` Kafka message — no `service` RPC block).
- **gRPC servers (`@GrpcService`):** `checklist-service` (`9093`), `company-service` (`9192`), `project-service` (`9094`), `user-service` (`9091`, hosting `UserService` & `RecipientResolverService`), `file-service` (`9099`).
- **gRPC clients (configured targets / manual `ManagedChannel` usage):**
  - `email-service` → `user-service` (`9091`), `checklist-service` (`9093`)
  - `notification-service` → `user-service` (`9091`)
  - `user-service` → `project-service` (`9094`)
  - `company-service` → `user-service` (`9091`), `checklist-service` (`9093`)
  - `project-service` → `user-service` (`9091`), `company-service` (`9192`), `file-service` (`9099`)
  - `payment-service` → `user-service` (`9091`), `project-service` (`9094`)
  - `operation-service` → configured client ports `9091`, `9192`, `9099`
  - Shared helper: `shared/odc-common-lib` (`CommonGrpcConfig`)

### 4.2 Kafka Event Models (`shared/odc-common-lib/src/main/proto/event_models/`)
10 event schemas:
`contact_user_created_event.proto`, `cv_analysis_event.proto`, `milestone_approved_event.proto`, `notification_event.proto`, `password_reset_event.proto`, `payment_success_event.proto`, `project_update_required_event.proto`, `review_company_info_event.proto`, `send_otp_event.proto`, `user_created_event.proto`.

Outbox schedulers emitting events via `EventPublisher`:
- `domain-services/operation-service/.../scheduler/OperationOutboxScheduler.java`
- `domain-services/payment-service/.../scheduler/PaymentOutBoxScheduler.java`
- `domain-services/project-service/.../scheduler/ProjectOutBoxScheduler.java`

## 5. Docker & Reverse Proxy Layout (`docker/`)

- `docker-compose.api.yml`: Runs 6 services (`eureka-server`, `user-service`, `notification-service`, `checklist-service`, `company-service`, `api-gateway`) on `labOdc-network` using `env_file: ./.env`.
- `docker-compose.db.yml`: PostgreSQL (pinned digest) + Redis `6.2.18`.
- `docker-compose.kafka.yml`: Confluent Zookeeper `7.3.2` + Kafka `7.3.2`.
- `docker-compose.traefik.yml` + `docker/traefik/{traefik.yml,dynamic_conf.yml}`: Traefik `v2.9` reverse proxy and TLS terminator.
