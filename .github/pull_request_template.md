## Summary
<!-- What changed and why? -->

## Related Issue / Task
<!-- e.g., Closes #123 | TD-005 | ADR-0002 -->

## Change Type
- [ ] Bug fix
- [ ] Feature
- [ ] Refactoring
- [ ] Performance improvement
- [ ] Security improvement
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
- [ ] `docker/` / `.github/` / `odc-parent/` / `.agents/` / `docs/ai/`

## Implementation Details
<!-- Significant technical changes, design decisions, and non-obvious trade-offs -->

## Architecture Impact
<!-- Service boundaries, shared-lib changes, ADR link if applicable, or "None" -->

## Security Impact
<!-- Auth/RBAC (`Role` enum), BOLA/IDOR, input validation, PayOS/OTP/S3, secrets, or "None" -->

## Performance Impact
<!-- DB queries/indexes, N+1, gRPC `ManagedChannel`, Kafka/outbox schedulers, caching, or "None" -->

## Breaking Changes
<!-- REST (`ApiResponse`), gRPC `.proto`, Kafka schemas, config env vars, or "None" -->

## Database Changes
<!-- Entity/schema changes, `ddl-auto` impact, migrations/backfill plan, or "None" -->

## Testing
<!-- List exact commands executed and honest status: Passed / Failed / Not executed / Not applicable -->
| Command / Check | Status | Notes |
| :--- | :--- | :--- |
| `./.agents/scripts/targeted-maven-check.sh <module> test-compile` | | |
| `./.agents/scripts/targeted-maven-check.sh <module> test` | | |
| `./.agents/scripts/secret-scan.sh --changed` | | |

## Verification Evidence
<!-- Relevant concise logs, test counts, measurements, or screenshots (NEVER paste secrets) -->

## Risk and Rollback
<!-- Deployment risks and exact rollback steps (note: `ci-cd.yml` runs on push to `main`) -->

## Checklist
- [ ] Changes follow project conventions.
- [ ] Existing behavior is preserved or approved changes are documented.
- [ ] Security implications reviewed.
- [ ] Performance implications reviewed.
- [ ] Relevant tests completed.
- [ ] Documentation updated where necessary.
- [ ] No secrets introduced.
- [ ] No unrelated changes included.
