---
name: dependency-analysis
description: >-
  Analyzes Maven module dependencies, odc-parent BOM versions, internal shared-lib coupling,
  third-party libraries, and known version/CVE risks in odc-server. Use when adding/upgrading
  dependencies, diagnosing build mismatches, or evaluating cross-module blast radius.
---

# Dependency Analysis

## Purpose
Keep Maven dependencies consistent, minimal, compatible with Java 17 / Spring Boot `3.2.0` / Spring Cloud `2023.0.2`, and free of unintended cross-module coupling.

## Activation Conditions
- Adding, removing, or upgrading dependencies in `odc-parent/pom.xml` or any service `pom.xml`.
- Assessing blast radius of changes to `shared/odc-common` or `shared/odc-common-lib`.
- Auditing third-party library risks (PayOS, Firebase Admin, AWS S3, gRPC/Protobuf, `jjwt`, `springdoc`, etc.).

## Negative Activation Conditions
- Do NOT activate for pure Java logic changes that do not touch `pom.xml` or module imports.

## Required Context
- `odc-parent/pom.xml` (centralized versions; note existing `com.labodc` mismatch tracked in `TD-008` and commented Testcontainers BOM)
- Affected module `pom.xml` files
- `docs/ai/architecture/PROJECT_OVERVIEW.md`

## Execution Procedure
1. Map internal dependencies (`odc-common`, `odc-common-lib`) and verify zero domain-to-domain module imports.
2. Check whether version overrides belong in `odc-parent/pom.xml` properties/dependencyManagement rather than duplicating versions in service POMs.
3. Verify compatibility with Java 17, Spring Boot `3.2.0`, Spring Cloud `2023.0.2`, Protobuf `3.21.7`, and gRPC `1.59.0` (especially `grpc-java` / `net.devh` alignment).
4. Evaluate whether the dependency is genuinely necessary (avoid adding heavy libraries for trivial helpers) and check license/maintenance/known advisory status — **never fabricate CVEs**.
5. Identify affected CI build triggers (recall `ci-cd.yml` currently does NOT rebuild dependents when `shared/*` or `odc-parent` changes — `TD-006`).

## Expected Output
- Dependency impact matrix + compatibility/risk findings (`FINDING_SCHEMA.md`) + exact Maven command to validate (`mvn -f odc-parent/pom.xml -pl ... -am validate` or `test-compile`).

## Validation Checklist
- [ ] All version claims copied directly from actual `pom.xml` files.
- [ ] Cross-module rebuild/CI impact noted.
- [ ] Zero unverified CVEs or unnecessary new dependencies added.

## Stop Conditions
- Stop before upgrading Spring Boot, Spring Cloud, Java target, Protobuf/gRPC majors, or installing new external packages without explicit approval.

## Related Skills
- `architecture-review`, `security-audit`, `repository-analysis`
