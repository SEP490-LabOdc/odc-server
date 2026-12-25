---
name: dependency-analysis
description: >-
  Analyzes Maven module dependencies, odc-parent BOM versions, internal shared-lib coupling,
  third-party libraries, and verified version/CVE risks in odc-server without modifying POMs.
---

# Dependency Analysis

## Purpose
Keep Maven dependencies consistent, minimal, compatible with Java 17 / Spring Boot `3.2.0` / Spring Cloud `2023.0.2`, and free of unintended cross-module coupling or unassessed advisories.

## Activation Conditions
- Reviewing proposed additions, removals, or upgrades in `odc-parent/pom.xml` or service `pom.xml` files.
- Assessing blast radius of changes to `shared/odc-common` or `shared/odc-common-lib`.
- Auditing third-party library risks (PayOS, Firebase Admin, AWS S3, gRPC/Protobuf, `jjwt`, `springdoc`, etc.).

## Negative Activation Conditions
- Do NOT activate for pure Java logic changes that do not touch `pom.xml` or module imports.
- Do NOT edit `pom.xml` files or install new libraries directly.

## Required Context
- `odc-parent/pom.xml` (centralized versions; note `com.labodc` mismatch in `TD-008` and commented Testcontainers BOM)
- Affected module `pom.xml` files (read-only)
- `docs/ai/architecture/PROJECT_OVERVIEW.md`

## Execution Procedure
1. Map internal dependencies (`odc-common`, `odc-common-lib`) and verify zero domain-to-domain module imports.
2. Check whether version overrides belong in `odc-parent/pom.xml` properties/dependencyManagement rather than duplicating versions in service POMs.
3. Verify compatibility with Java 17, Spring Boot `3.2.0`, Spring Cloud `2023.0.2`, Protobuf `3.21.7`, and gRPC `1.59.0` (`net.devh` alignment).
4. Evaluate necessity, license/maintenance, and known advisory status — **never fabricate CVEs**.
5. Identify affected CI build triggers (note `ci-cd.yml` does NOT rebuild dependents when `shared/*` or `odc-parent` changes — `TD-006`).

## Expected Output
- Dependency impact matrix + compatibility/risk findings (`FINDING_SCHEMA.md`) + recommended read-only Maven validation command (`mvn -f odc-parent/pom.xml -pl ... -am validate` or `test-compile`) + follow-up GitHub Issue candidates.

## Validation Checklist
- [ ] All version claims copied directly from actual `pom.xml` files.
- [ ] Cross-module rebuild/CI impact noted.
- [ ] Zero fabricated CVEs and zero `pom.xml` modifications made.

## Stop Conditions
- Stop before recommending unverified major upgrades or adding dependencies without explicit human approval and trade-off review.

## Related Skills
- `architecture-review`, `security-audit`, `repository-analysis`
