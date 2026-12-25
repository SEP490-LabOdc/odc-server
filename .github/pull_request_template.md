## Summary
<!-- What changed and why? -->

## Related Issue / Task & Lifecycle
<!-- e.g., Closes #123 | TD-010 | ADR-0002 | Lifecycle: PROPOSED -> DISCUSSION -> ACCEPTED -> IMPLEMENTED -> VERIFIED -->

## Change Type
- [ ] Governance / Review Report / AI Documentation *(no application code changes)*
- [ ] Bug fix *(human-implemented)*
- [ ] Feature *(human-implemented)*
- [ ] Refactoring *(human-implemented)*
- [ ] Performance improvement *(human-implemented)*
- [ ] Security improvement *(human-implemented)*
- [ ] Documentation
- [ ] Infrastructure

## Affected Modules
<!-- Check all impacted modules -->
- [ ] `shared/odc-common`
- [ ] `shared/odc-common-lib` (gRPC `.proto` / Kafka event models)
- [ ] `infrastructure/api-gateway`
- [ ] `infrastructure/eureka-server`
- [ ] `infrastructure/config-server`
- [ ] `infrastructure/email-service`
- [ ] `infrastructure/file-service`
- [ ] `domain-services/user-service`
- [ ] `domain-services/company-service`
- [ ] `domain-services/checklist-service`
- [ ] `domain-services/project-service`
- [ ] `domain-services/notification-service`
- [ ] `domain-services/payment-service`
- [ ] `domain-services/operation-service`
- [ ] `perf-tests/` *(isolated performance test artifacts only)*
- [ ] `.agents/` / `docs/ai/` / `AGENTS.md` / `.github/ISSUE_TEMPLATE/` / `.github/pull_request_template.md` *(governance-only)*
- [ ] `docker/` / `.github/workflows/` / `odc-parent/` *(human-only)*

## Implementation / Governance Details
<!-- Significant technical changes, governance findings, design decisions, and non-obvious trade-offs -->

## Architecture Impact
<!-- Service boundaries, shared-lib changes, scalability, ADR link if applicable, or "None" -->

## Security Impact
<!-- Auth/RBAC (`Role` enum), BOLA/IDOR, DoS/resource exhaustion, PayOS/OTP/S3, secrets, or "None" -->

## Performance Impact
<!-- DB queries/indexes, N+1, gRPC `ManagedChannel`, Kafka/outbox schedulers, caching, SLO/percentile evidence, or "None" -->

## Breaking Changes
<!-- REST (`ApiResponse`), gRPC `.proto`, Kafka schemas, config env vars, or "None" -->

## Database Changes
<!-- Entity/schema changes, `ddl-auto` impact, migrations/backfill plan, or "None" -->

## Testing & Verification
<!-- List exact commands executed and honest status: Passed / Failed / Not executed / Not applicable -->
| Command / Check | Status | Notes |
| :--- | :--- | :--- |
| `./.agents/scripts/validate-architecture.sh` | | |
| `./.agents/scripts/targeted-maven-check.sh <module> test-compile` | | |
| `./.agents/scripts/targeted-maven-check.sh <module> test` | | |
| `./.agents/scripts/secret-scan.sh --changed` | | |

## Verification Evidence
<!-- Relevant concise logs, test counts, measurements, or screenshots (NEVER paste secrets) -->

## Known Limitations, Risk & Rollback
<!-- Remaining limitations, deployment risks, and exact rollback steps (note: `ci-cd.yml` runs on push to `main`) -->

## Checklist
- [ ] Changes follow project conventions and governance boundaries.
- [ ] Governance-only PRs contain **zero application source/test/build/infra changes** and are clearly labeled.
- [ ] Existing behavior is preserved or approved changes are documented.
- [ ] Security and performance implications reviewed.
- [ ] Relevant verification checks completed honestly.
- [ ] Documentation updated where necessary.
- [ ] No secrets introduced; no unrelated changes included.
- [ ] Human review & merge required (AI must never approve or merge PRs).
