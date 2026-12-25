---
name: performance-analysis
description: >-
  Analyzes database access, JPA N+1 risks, gRPC ManagedChannel lifecycle, Kafka/outbox schedulers,
  Redis caching, WebFlux blocking calls, and memory usage in odc-server. Use when investigating slow
  paths, scalability bottlenecks, or reviewing high-traffic changes.
---

# Performance Analysis

## Purpose
Spot credible latency, throughput, concurrency, and resource-usage risks in `odc-server` while strictly separating static suspicions from measured bottlenecks.

## Activation Conditions
- Investigating slow endpoints, heavy queries, scheduler delays, or high memory/CPU usage.
- Reviewing changes touching repositories, JPA entities, `GenericSpecification`, gRPC configs/clients, Kafka consumers, outbox schedulers, Redis, `file-service` streams, or reactive `api-gateway` filters.

## Negative Activation Conditions
- Do NOT activate for simple CRUD DTO additions, enum updates, or documentation edits with no runtime hot-path impact.

## Required Context
- `.agents/rules/performance.md`
- `docs/ai/context/FINDING_SCHEMA.md`
- Relevant service `application.yml` (pool/timeout/Kafka config), repositories, services, schedulers, `GrpcConfig`

## Execution Procedure
1. Identify performance-sensitive paths (high-QPS endpoints, batch schedulers, cross-service chains, file I/O).
2. Inspect **JPA/DB access**: N+1 patterns, repository calls inside loops, missing pagination, `FetchType.EAGER` collections, missing indexes (escalate deeper schema checks to `database-review`).
3. Inspect **gRPC & network I/O**: `ManagedChannel` creation/reuse/shutdown, missing deadlines/timeouts, gRPC calls executed inside `@Transactional` blocks (connection pool starvation).
4. Inspect **Kafka & schedulers**: `OperationOutboxScheduler`, `PaymentOutBoxScheduler`, `ProjectOutBoxScheduler`, `DynamicFeeDistributionScheduler` — batch sizes, locking for multi-instance safety, retry/backoff, non-blocking listeners.
5. Inspect **gateway & memory**: blocking calls on WebFlux event loop in `api-gateway`, unbounded collections, full-file buffering in `file-service`.
6. Propose concrete measurements (query count / Hibernate stats, `EXPLAIN ANALYZE`, Actuator metrics, load test) before recommending invasive optimizations.

## Expected Output
- Findings per `docs/ai/context/FINDING_SCHEMA.md`, explicitly marked `Confirmed (measured)` or `Hypothesis (static analysis)`.
- Measurement plan + ranked low-risk optimizations + validation criteria.

## Validation Checklist
- [ ] Zero fabricated benchmarks or unverified speedup claims.
- [ ] Authz/financial freshness trade-offs flagged for any caching suggestion.
- [ ] DB schema/index proposals note migration coordination (`TD-004`).

## Stop Conditions
- Stop before applying speculative optimizations (e.g., adding Redis caches or rewriting queries) without baseline measurements or explicit approval.

## Related Skills
- `database-review`, `architecture-review`, `code-review`
