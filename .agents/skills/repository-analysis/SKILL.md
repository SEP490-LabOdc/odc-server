---
name: repository-analysis
description: >-
  Performs evidence-based, read-only structural discovery of SEP490-LabOdc/odc-server modules,
  dependencies, communication wiring, and documented-vs-actual drift for governance tasks.
---

# Repository Analysis

## Purpose
Map the actual implemented state of `odc-server` (or a targeted subset of its 14 Maven modules) without assuming external documentation matches code.

## Activation Conditions
- Refreshing `docs/ai/architecture/PROJECT_OVERVIEW.md` or `DOCUMENTED_VS_ACTUAL.md`.
- Scoping an unfamiliar module, cross-service flow, or build/deployment setup before review or planning.
- Starting a broad architecture, security, performance, or technical debt assessment.

## Negative Activation Conditions
- Do NOT activate for narrow PR reviews where affected modules are already confirmed.
- Do NOT modify application source code, POMs, Docker, or CI files.

## Required Context
- `docs/ai/architecture/PROJECT_OVERVIEW.md`
- `docs/ai/architecture/DOCUMENTED_VS_ACTUAL.md`
- `odc-parent/pom.xml` (only when checking module list or versions; read-only)

## Execution Procedure
1. Scope the scan to the requested modules (avoid reading all ~450 Java files when only 1–2 modules matter).
2. Inspect `pom.xml`, `Dockerfile`, `src/main/resources/application*.yml` (NEVER print secret values), and package layout.
3. Trace internal dependencies (`com.odc:odc-common`, `odc-common-lib`), gRPC (`@GrpcService`, `ManagedChannel`), and Kafka (`@KafkaListener`, `EventPublisher`, `*Outbox*`).
4. Cross-check against `api-gateway` routes and `SEP490-LabOdc/project-docs` when drift is relevant.
5. Distinguish **Confirmed** facts (directly observed in files) from **Documented/Planned** items and **Hypotheses**.

## Expected Output
- Concise module/topology summary table (paths, ports, DBs, contracts, key classes), documented-vs-actual discrepancies per `FINDING_SCHEMA.md`, and recommended governance doc updates.

## Validation Checklist
- [ ] Every module path, port, DB name, and class cited was verified directly from repo files.
- [ ] Zero secret/credential literals printed or copied.
- [ ] Temporary/planned items are separated from implemented facts.

## Stop Conditions
- Stop and report if the task requires reading inaccessible private repositories or credentials.

## Related Skills
- `architecture-review`, `dependency-analysis`, `documentation-maintenance`, `technical-debt-management`
