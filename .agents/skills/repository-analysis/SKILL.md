---
name: repository-analysis
description: >-
  Performs evidence-based structural discovery of SEP490-LabOdc/odc-server modules, dependencies,
  communication wiring, and documented-vs-actual drift. Use when onboarding to an unfamiliar module,
  refreshing persistent project knowledge, or verifying repo topology before a large change.
---

# Repository Analysis

## Purpose
Map the actual implemented state of `odc-server` (or a targeted subset of its 14 Maven modules) without assuming external documentation matches code.

## Activation Conditions
- Refreshing `docs/ai/architecture/PROJECT_OVERVIEW.md` or `DOCUMENTED_VS_ACTUAL.md`.
- Exploring an unfamiliar module, cross-service flow, or build/deployment setup.
- Starting a broad technical debt or architecture baseline review.

## Negative Activation Conditions
- Do NOT activate for single-file typo fixes, localized unit test writing, or PR reviews where affected modules are already known.

## Required Context
- `docs/ai/architecture/PROJECT_OVERVIEW.md`
- `docs/ai/architecture/DOCUMENTED_VS_ACTUAL.md`
- `odc-parent/pom.xml` (only when checking module list or versions)

## Execution Procedure
1. Scope the scan to the requested modules (avoid reading all ~450 Java files when only 1–2 modules matter).
2. Inspect `pom.xml`, `Dockerfile`, `src/main/resources/application*.yml` (NEVER print secret values), and package layout (`config`, `controller`, `dto`, `entity`, `event`, `grpc`, `repository`, `scheduler`, `security`, `service`).
3. Trace internal dependencies (`com.odc:odc-common`, `odc-common-lib`), gRPC (`@GrpcService`, `ManagedChannel`), and Kafka (`@KafkaListener`, `EventPublisher`, `*Outbox*`).
4. Cross-check against `api-gateway` routes and `SEP490-LabOdc/project-docs` when drift is relevant.
5. Distinguish **Confirmed** facts (directly observed in files) from **Documented/Planned** items and **Hypotheses**.

## Expected Output
- Concise module/topology summary table (paths, ports, DBs, contracts, key classes).
- Documented-vs-actual discrepancies formatted per `docs/ai/context/FINDING_SCHEMA.md`.
- Recommended doc updates (do not modify `PROJECT_OVERVIEW.md` unless authorized).

## Validation Checklist
- [ ] Every module path, port, DB name, and class cited was verified directly from repo files.
- [ ] Zero secret/credential literals printed or copied.
- [ ] Temporary/planned items are separated from implemented facts.

## Stop Conditions
- Stop and ask the user if the task requires cloning/reading inaccessible private repositories or credentials.

## Related Skills
- `architecture-review`, `dependency-analysis`, `documentation-maintenance`, `technical-debt-management`
