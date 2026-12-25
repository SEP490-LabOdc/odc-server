---
name: workflow-performance-review
description: >-
  Executes Workflow C (8-step Performance Review) covering hot paths, JPA/PostgreSQL, gRPC/Kafka
  communication, resource usage, measurement plans, and validation criteria in odc-server.
  Invoke with /workflow-performance-review.
---

# Workflow C: Performance Review

## Purpose
Identify credible performance and scalability bottlenecks with strict separation between measured facts and static hypotheses.

## Invocation
- Slash command: `/workflow-performance-review`
- Natural language: "Review performance of `project-service` / outbox schedulers / payment queries."

## Activation & Negative Conditions
- **Use when:** Investigating slow paths, reviewing DB/query/scheduler/gRPC/Redis/WebFlux code, or planning scalability improvements.
- **Do not use when:** Reviewing pure docs, static enums, or non-hot-path cosmetic refactors.

## Specialist Routing
- Primary: **Performance Agent** (`docs/ai/agents/performance-agent.md`)
- Conditional: **Architecture Agent** (cross-service fan-out / caching topology), **Security Agent** (if caching touches authz/sensitive data)

## Step-by-Step Procedure
1. **Identify performance-sensitive paths:** Endpoints, batch schedulers, high-fanout gRPC flows, Kafka consumers, file uploads/downloads.
2. **Review database access:** Apply `database-review` for N+1 risks, pagination, indexes, fetch strategies, and long `@Transactional` blocks.
3. **Analyze service communication:** Check `ManagedChannel` lifecycle, timeouts/deadlines, gRPC loops, and Kafka batch/retry behavior.
4. **Review resource utilization:** Check connection pools, WebFlux event-loop blocking (`api-gateway`), Redis TTLs, and in-memory buffering (`file-service`).
5. **Identify potential bottlenecks:** Format each per `docs/ai/context/FINDING_SCHEMA.md` clearly labeled `Confirmed (measured)` or `Hypothesis (static analysis)`.
6. **Recommend measurements:** Specify exact profiling/query-plan/load-test evidence needed (e.g., `EXPLAIN ANALYZE`, Hibernate SQL count, Actuator metrics).
7. **Propose optimizations:** Rank low-risk, incremental changes with trade-offs and effort estimates.
8. **Define validation criteria:** Set clear before/after metrics and rollback checks.

## Quality Gate & Expected Output
Zero fabricated benchmarks. Clearly state which checks were `Not executed` (e.g., no live DB/load environment).

## Stop Conditions
- Do not modify code, DB indexes, or caching configs until baseline measurements or explicit approval are confirmed.

## Related Skills
- `performance-analysis`, `database-review`, `architecture-review`, `technical-debt-management`
