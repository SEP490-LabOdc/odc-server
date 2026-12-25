---
description: Performance & Reliability Engineering governance rules for JPA/PostgreSQL, Redis, gRPC, Kafka/outbox schedulers, WebFlux, and empirical testing.
---

# Performance & Reliability Rules

- **Core principle:** AI measures, analyzes, tests, and governs performance. **Humans implement performance optimizations.** Never modify application code, DB indexes, or production configs to optimize performance.
- **Evidence first:** Label every finding **`Confirmed (measured)`** or **`Hypothesis (static analysis)`**. Never fabricate benchmarks, latency percentiles, throughput, or memory figures. Report planned-only tests as `Not executed`.
- **Six testing types (governed by `/workflow-performance-testing`):**
  - *Performance*, *Load*, *Stress*, *Soak/Endurance*, *Spike*, and *Scalability* testing.
- **Safety gate (mandatory before executing tests):**
  - Confirm target environment is explicitly authorized non-production.
  - Verify safe test data/accounts and isolate external integrations (`PayOS`, SMTP, Firebase, S3, Gemini).
  - Never run uncontrolled stress tests against production, generate uncontrolled external traffic, or modify production databases/configs.
  - Keep any isolated test scripts strictly under `perf-tests/` (requires authorization via `force_ask`).
- **Tool discipline:** Select tools matching actual `odc-server` needs and environment (`k6`, JMeter, Gatling, Locust, `ab`/`wrk`, Prometheus, Grafana, OpenTelemetry, Jaeger, PostgreSQL `EXPLAIN` / `EXPLAIN ANALYZE`). Never install all tools indiscriminately.
- **Required reporting & acceptance criteria:** Completed assessments must include all **18 mandatory fields** defined in `docs/ai/architecture/PERFORMANCE_AND_RELIABILITY_GOVERNANCE.md` (including average, p50, p90, p95, p99, RPS/TPS, error/timeout rates, CPU/memory, DB metrics, saturation, baseline/SLO comparison, limitations, remediation, and follow-up issue refs). Label undefined thresholds as **`Proposed`** until human-approved.
- **Static review hotspots:**
  - **JPA/PostgreSQL:** N+1 queries, repo calls inside loops, missing `Pageable`/`PageResponse`, missing indexes (FKs, `is_deleted`, status, outbox columns), `ddl-auto: update` risks.
  - **gRPC:** `ManagedChannel` reuse/shutdown, calls inside loops or `@Transactional` blocks, missing deadlines/fallbacks.
  - **Kafka & schedulers:** Batching, multi-instance locking, retry backoff, poison-pill handling in `OperationOutboxScheduler`, `PaymentOutBoxScheduler`, `ProjectOutBoxScheduler`, `DynamicFeeDistributionScheduler`; idempotent non-blocking listeners.
  - **Caching & resources:** Redis TTL/invalidation/authz freshness trade-offs, WebFlux event-loop blocking (`api-gateway`), unbounded heap/S3 buffering (`file-service`).
