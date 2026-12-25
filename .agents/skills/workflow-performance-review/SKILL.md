---
name: workflow-performance-review
description: >-
  Executes the static Performance Review governance workflow (Hot Paths -> DB/JPA -> gRPC/Kafka ->
  Resources -> Findings -> Measurement Plan -> GitHub Issues). Invoke with /workflow-performance-review.
---

# Workflow: Performance Review

## Purpose
Identify credible performance, database, concurrency, and scalability risks through static code/config governance review, separating hypotheses from measured facts and routing empirical testing to `/workflow-performance-testing`.

## Invocation
- Slash command: `/workflow-performance-review`
- Natural language: "Review performance of `project-service` / outbox schedulers / payment queries."

## Activation & Negative Conditions
- **Use when:** Reviewing hot paths, JPA/PostgreSQL queries, gRPC channels, Kafka/outbox schedulers, Redis caching, or WebFlux event-loop risks.
- **Do not use when:** Running empirical load/stress/soak/spike/scalability tests (use `/workflow-performance-testing`) or modifying app code to optimize.

## Lifecycle Alignment
Surfaces findings at **`PROPOSED`** with measurement plans; human-implemented fixes are verified via `/workflow-performance-testing` toward **`VERIFIED`**. Full lifecycle: `PROPOSED → DISCUSSION → ACCEPTED → IMPLEMENTED → VERIFIED`.

## Specialist Routing
- Primary: **Performance Reviewer** (`docs/ai/agents/performance-reviewer.md`)
- Conditional: **Architecture Reviewer** (scaling topology / caching), **Security Reviewer** (DoS vectors / caching authz freshness)
- Publishing: **GitHub Coordinator** (`docs/ai/agents/github-coordinator.md`)

## Step-by-Step Procedure
1. **Identify hot paths:** Endpoints, batch schedulers, high-fanout gRPC flows, Kafka consumers, S3 I/O.
2. **Database review:** Apply `database-review` for N+1, pagination, indexes, `EXPLAIN` needs, and `@Transactional` scope.
3. **Service communication:** Check `ManagedChannel` reuse/deadlines, gRPC loops, and Kafka batch/locking/retry behavior.
4. **Resource utilization:** Check connection pools, WebFlux blocking (`api-gateway`), Redis TTL/invalidation, heap/S3 buffering (`file-service`).
5. **Classify findings:** Format per `FINDING_SCHEMA.md` clearly labeled `Confirmed (measured)` or `Hypothesis (static analysis)`.
6. **Measurement plan:** Define exact metrics/query-plans/test types needed under `/workflow-performance-testing` (mark undefined SLOs `Proposed`).
7. **Remediation options & GitHub Issues:** Rank incremental options for human engineers, deduplicate open+closed issues, and publish confirmed issues via `github-governance-publishing`.

## Quality Gate & Expected Output
Zero fabricated benchmarks. Explicitly state unexecuted checks (`Not executed`). Return findings, measurement plan, handoff to `/workflow-performance-testing`, and issue URLs.

## Stop Conditions
- Do NOT modify application source code, DB indexes, or caching configs.

## Related Skills
- `performance-analysis`, `performance-testing`, `database-review`, `architecture-review`, `github-governance-publishing`
