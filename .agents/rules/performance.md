---
description: Performance analysis rules for JPA/PostgreSQL, Redis, gRPC channels, Kafka/outbox schedulers, and evidence-based optimization.
---

# Performance Rules

- **Evidence first:** Clearly label every performance observation as **Confirmed (measured)** or **Suspected (static analysis)**. Never claim latency, throughput, or memory improvements without reproducible before/after evidence.
- **JPA / PostgreSQL:**
  - Watch for N+1 queries on lazy associations and loops calling repository methods.
  - Require pagination (`Pageable` / `PageResponse`) on list endpoints.
  - Check indexes on foreign keys, `is_deleted`, status filters, outbox polling columns, and frequent lookup keys before proposing schema changes.
  - Flag `ddl-auto: update` risks on large tables and missing Flyway/Liquibase migrations.
- **gRPC & inter-service communication:**
  - Check `ManagedChannel` lifecycle and reuse — avoid creating a new channel per request or leaking channels without shutdown.
  - Watch for synchronous gRPC call fan-out/chains inside loops or `@Transactional` blocks (risk of holding DB connections during network I/O).
  - Verify timeouts/deadlines and fallback handling exist on cross-service calls.
- **Kafka & schedulers:**
  - Inspect outbox schedulers (`OperationOutboxScheduler`, `PaymentOutBoxScheduler`, `ProjectOutBoxScheduler`) and `DynamicFeeDistributionScheduler` for batching, locking (multi-instance duplicate processing), retry backoff, and poison-pill handling.
  - Verify Kafka listeners are idempotent and do not perform unbounded blocking operations.
- **Caching & resources:** Review Redis TTLs, key collision risks, and cache invalidation before recommending caching. Avoid unbounded in-memory lists/maps or loading large S3 files fully into heap in `file-service`.
