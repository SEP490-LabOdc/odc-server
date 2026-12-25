---
name: performance-analysis
description: >-
  Analyzes database access, JPA N+1 risks, gRPC ManagedChannel lifecycle, Kafka/outbox schedulers,
  Redis caching, WebFlux blocking calls, memory usage, and SLO alignment in odc-server without
  modifying application code.
---

# Performance Analysis

## Purpose
Spot credible latency, throughput, concurrency, and resource-usage risks in `odc-server` while strictly separating static suspicions from measured bottlenecks and routing empirical testing to `performance-testing`.

## Activation Conditions
- Investigating slow endpoints, heavy queries, scheduler delays, or high memory/CPU usage.
- Reviewing changes touching repositories, JPA entities, `GenericSpecification`, gRPC configs/clients, Kafka consumers, outbox schedulers, Redis, `file-service` streams, or reactive `api-gateway` filters.

## Negative Activation Conditions
- Do NOT activate for simple DTO additions, enum updates, or documentation edits with no runtime hot-path impact.
- Do NOT modify application source code, DB indexes, or caching configs to optimize performance.

## Required Context
- `.agents/rules/performance.md`
- `docs/ai/architecture/PERFORMANCE_AND_RELIABILITY_GOVERNANCE.md`
- `docs/ai/context/FINDING_SCHEMA.md`
- Relevant service `application.yml`, repositories, services, schedulers, `GrpcConfig` (read-only)

## Execution Procedure
1. Identify performance-sensitive paths (high-QPS endpoints, batch schedulers, cross-service chains, file I/O).
2. Inspect **JPA/DB access**: N+1 patterns, repository calls inside loops, missing pagination, `FetchType.EAGER` collections, missing indexes (escalate deeper schema/`EXPLAIN` review to `database-review`).
3. Inspect **gRPC & network I/O**: `ManagedChannel` creation/reuse/shutdown, missing deadlines/timeouts, gRPC calls inside `@Transactional` blocks.
4. Inspect **Kafka & schedulers**: `OperationOutboxScheduler`, `PaymentOutBoxScheduler`, `ProjectOutBoxScheduler`, `DynamicFeeDistributionScheduler` — batch sizes, locking for multi-instance safety, retry/backoff, non-blocking listeners.
5. Inspect **gateway & memory**: blocking calls on WebFlux event loop in `api-gateway`, unbounded collections, full-file buffering in `file-service`, Redis TTL/invalidation/authz trade-offs.
6. Define **measurement & SLO handoff**: specify exact query plans (`EXPLAIN ANALYZE` non-prod), Actuator metrics, or test types needed under `/workflow-performance-testing` (label undefined thresholds as `Proposed`).

## Expected Output
- Findings per `docs/ai/context/FINDING_SCHEMA.md` explicitly marked `Confirmed (measured)` or `Hypothesis (static analysis)`, measurement/retest handoff plan, ranked remediation options for humans, and follow-up GitHub Issue candidates.

## Validation Checklist
- [ ] Zero fabricated benchmarks or unverified speedup claims.
- [ ] Authz/financial freshness trade-offs flagged for caching proposals.
- [ ] Zero application code or production config modifications made.

## Stop Conditions
- Stop before applying any optimization directly; hand off empirical verification to `performance-testing` and publish confirmed issues via `github-governance-publishing`.

## Related Skills
- `performance-testing`, `database-review`, `architecture-review`, `code-review`, `workflow-performance-review`
