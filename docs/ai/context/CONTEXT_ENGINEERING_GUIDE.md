# Context Engineering Guide

Purpose: Keep AI sessions accurate, consistent, and token-efficient across long-running engineering tasks on `SEP490-LabOdc/odc-server` (14 Maven modules, ~450+ Java files).

## 1. Platform Context Budgets (Antigravity)

- **Single rule file cap:** `24,000` bytes (files larger than 24 KB are truncated on line boundaries). Keep `AGENTS.md` well under this cap.
- **Aggregate always-on rules budget:** `20,000` tokens across `AGENTS.md` + always-on rules.
- **Topic rules loading:** If `.agents/rules/*.md` are not auto-injected alongside `AGENTS.md` in a given Antigravity runtime, read only the matching `.agents/rules/<topic>.md` file(s) on demand.
- **Progressive disclosure:** Skills in `.agents/skills/*/SKILL.md` only inject their `name` and `description` at startup; full instructions load on demand when activated.

## 2. 8-Step Progressive Context Loading Protocol

1. **Classify the governance task** (requirement analysis, task planning, code review, security audit, architecture review, performance review/testing, technical debt, progress review, governance docs).
2. **Identify affected modules** using the minimal map in Section 3 below.
3. **Apply governance rules** (`AGENTS.md` + matching `.agents/rules/*.md`, read on demand if not auto-injected).
4. **Load module docs** from `docs/ai/architecture/PROJECT_OVERVIEW.md` (only the relevant rows/sections).
5. **Activate matching skill(s)** from `.agents/skills/` (never load all 27 skills — 18 core + 9 workflow — at once).
6. **Check related ADRs & debt** (`docs/ai/decisions/`, `docs/ai/technical-debt/TECH_DEBT_REGISTER.md`).
7. **Inspect targeted source files** (read-only: diffs, service/repository/controller/gRPC/event files, and `application.yml`).
8. **Expand only when dependencies require it** (e.g., `odc-common-lib` `.proto` consumers/producers or `api-gateway` routes).

## 3. Per-Module Minimal Context Map

| Module | First Files to Inspect | Cross-Module Dependencies to Check |
| :--- | :--- | :--- |
| `shared/odc-common` | `pom.xml`, `entity/Base*.java`, `dto/ApiResponse.java`, `constant/Role.java`, `exception/GlobalExceptionHandler.java` | All 7 domain services + `api-gateway`, `email-service`, `file-service` (10 modules); `odc-common-lib` does not depend on `odc-common` |
| `shared/odc-common-lib` | `pom.xml`, `src/main/proto/**`, `config/Common{Grpc,Kafka}Config.java`, `event/EventPublisher.java` | Every gRPC server/client and Kafka producer/consumer |
| `infrastructure/api-gateway` | `src/main/resources/application.yml`, `security/JwtAuthenticationManager.java`, `filter/*` | Downstream route URIs + `odc-common` `JwtUtil` |
| `infrastructure/eureka-server` | `pom.xml`, `src/main/resources/application*.yml`, `config/*` | All Eureka clients + `docker-compose.api.yml` |
| `infrastructure/config-server` | `pom.xml`, `config-repo/*.yml`, `config/security/SecurityConfig.java` | Services importing `spring-cloud-starter-config` |
| `infrastructure/email-service` | `pom.xml`, `application.yml`, `service/OtpServiceImpl.java`, `event/handler/*`, `config/GrpcConfig.java` | `odc-common-lib` events, gRPC `checklist-service` (`9093`) & `user-service` (`9091`) |
| `infrastructure/file-service` | `pom.xml`, `application.yml`, `grpc/FileServiceGrpcImpl.java`, `controller/*`, `service/*` | `file_service.proto`, S3 config, `file_db` |
| `domain-services/user-service` | `pom.xml`, `application.yml`, `security/*`, `grpc/*`, `service/AuthServiceImpl.java`, `service/UserServiceImpl.java` | `user_service.proto`, `recipient_resolver_service.proto`, Kafka events, `api-gateway` |
| `domain-services/company-service` | `pom.xml`, `application.yml`, `grpc/*`, `event/**`, `service/CompanyServiceImpl.java` | `company_service.proto`, `review_company_info_event.proto`, `checklist-service` |
| `domain-services/checklist-service` | `pom.xml`, `application.yml`, `grpc/ChecklistGrpcServiceImpl.java`, `event/handler/*` | `checklist_service.proto`, `company-service` |
| `domain-services/project-service` | `pom.xml`, `application.yml`, `controller/*` (only target domain), `scheduler/*`, `event/*`, `grpc/*` | Largest module (138 files) — NEVER read whole module; scope by feature entity |
| `domain-services/notification-service` | `pom.xml`, `application.yml`, `security/Auth*Interceptor.java`, `event/handler/NotificationHandler.java` | `notification_event.proto`, `recipient_resolver_service.proto`, WebSocket, Firebase |
| `domain-services/payment-service` | `pom.xml`, `application.yml`, `controller/*`, `scheduler/*`, `event/handler/*`, `service/{Payment,Disbursement,WithdrawalAdmin}ServiceImpl.java` | `payment_service.proto`, `milestone_approved_event.proto`, `payment_success_event.proto`, PayOS |
| `domain-services/operation-service` | `pom.xml`, `application.yml`, `scheduler/OperationOutboxScheduler.java`, `service/*`, `controller/*` | `odc-common` `BaseOutbox`, `odc-common-lib` `EventPublisher` |

## 4. Token-Efficiency Rules

- Read specific line ranges or search with `rg` before opening large files.
- Summarize findings in structured schemas ([FINDING_SCHEMA.md](FINDING_SCHEMA.md)) rather than quoting entire classes.
- Never paste full build logs or raw secrets into persistent docs or handoffs.
- For large cross-cutting analyses (e.g., auditing 3+ services), delegate read-only research to isolated subagents (`research` or specialist subagent) so main Orchestrator context stays clean.
