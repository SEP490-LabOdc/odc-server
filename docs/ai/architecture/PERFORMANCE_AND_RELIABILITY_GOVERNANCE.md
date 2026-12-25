# Performance & Reliability Engineering Governance

> **Core principle:** *"AI measures, analyzes, tests, and governs performance. Humans implement performance improvements."*

This policy defines how the **AI Engineering Governance Assistant** governs performance, load, stress, soak/endurance, spike, and scalability testing across `SEP490-LabOdc/odc-server`.

---

## 1. Six Performance & Reliability Testing Types

| Type | Objective | Key Signals Observed |
| :--- | :--- | :--- |
| **Performance Testing** | Establish baseline latency, throughput, and resource metrics | Avg, p50, p90, p95, p99 latency; RPS/TPS; CPU/RAM; DB query time; N+1; pool usage; cache hit/miss; contention; logs/traces |
| **Load Testing** | Validate sustained normal & peak expected traffic against SLOs/SLAs | Throughput stability, tail latency under concurrency, capacity limits, error rate |
| **Stress Testing** | Push beyond expected capacity to find breaking points & failure modes | Breaking point (RPS/VUs), graceful degradation, recovery after load drop, cascading failures, saturation |
| **Soak / Endurance Testing** | Run sustained load over extended duration | Memory leaks, connection leaks, GC/heap drift, degradation over time, outbox/scheduler backlog |
| **Spike Testing** | Apply sudden traffic bursts & drops | Autoscaling/instance response, queue buildup, processing delays, recovery time |
| **Scalability Testing** | Measure throughput/latency as compute or DB resources scale | Vertical/horizontal scaling efficiency, DB bottlenecks, infrastructure limits |

---

## 2. Permission Boundaries

### AI MAY
- Inspect application source, configs, query patterns, logs, traces, and metrics (read-only).
- Create performance test plans, workload models, and isolated test scripts/configs under **`perf-tests/**`** (requires explicit authorization via `force_ask`; strictly separated from Maven modules, Docker, CI, and production).
- Execute approved, non-destructive performance tests against **explicitly authorized non-production environments** (`force_ask` enforced on load-test CLIs).
- Run approved read-only benchmark/diagnostic commands and PostgreSQL `EXPLAIN` / non-mutating `EXPLAIN ANALYZE` in authorized non-prod DBs.
- Produce performance reports, follow-up 10-field GitHub Issues, optimization recommendations, and targeted retest criteria.

### AI MUST NOT
- Modify application source code, DB schemas/indexes, or JVM/framework configs to optimize performance.
- Modify production infrastructure or production configurations.
- Execute uncontrolled stress tests against production.
- Generate uncontrolled traffic against external dependencies (`PayOS`, SMTP, Firebase, AWS S3, Google Gemini).
- Modify production databases or business data.
- Trigger destructive tests without explicit authorization.
- Fabricate measurements or report planned-only tests as completed.

---

## 3. Tool Evaluation & Selection Matrix

Do **not** install all tools automatically. Select only fit-for-purpose tools matching actual `odc-server` requirements and environment availability (current repo baseline: Spring Boot Actuator + Azure Application Insights Java agent `3.7.5`, PostgreSQL, Redis, Kafka, gRPC):

| Tool | Best Fit in `odc-server` | Adopt When |
| :--- | :--- | :--- |
| **k6** | REST/API load, stress, spike, and soak tests via `api-gateway` | Default choice for scriptable HTTP/JSON API workload scenarios in CI/staging |
| **Apache JMeter** | Multi-protocol or distributed load tests (HTTP/JDBC/gRPC plugins) | Complex distributed test rigs or existing JMeter `.jmx` assets |
| **Gatling** | JVM-friendly high-concurrency simulations | Team prefers Java/Scala DSL and rich HTML percentile reports |
| **Locust** | Python-based complex user-behavior flows | Multi-step stateful user journeys (onboarding → project → payment) |
| **Apache Bench (`ab`) / `wrk`** | Lightweight single-endpoint HTTP smoke benchmarks | Quick baseline checks on stateless endpoints |
| **Prometheus + Grafana** | Time-series scraping (`/actuator/prometheus`) & dashboards | Continuous metrics retention during load/soak/scalability runs |
| **OpenTelemetry + Jaeger** | Distributed tracing across `api-gateway` → gRPC → Kafka | Isolating cross-service latency fan-out and slow RPC spans |
| **PostgreSQL `EXPLAIN` / `EXPLAIN ANALYZE`** | Query execution plans, sequential scans, missing indexes | Investigating slow JPA/`GenericSpecification` or outbox queries (non-prod, non-mutating) |

*(Baseline note: No load test harness, Prometheus/Grafana stack, or documented SLO thresholds exist in the repo yet — tracked in `TD-011`.)*

---

## 4. Eight-Step Workflow (`/workflow-performance-testing`)

1. **Scope Definition** — target services, APIs, critical flows, env specs, dependencies, external integrations.
2. **Baseline Assessment** — existing metrics/logs/traces/query plans, architecture & infra inspection.
3. **Test Planning** — test type(s), tool selection, workload model, VUs/concurrency, ramp-up/down, duration, monitoring, thresholds.
4. **Safety Assessment (HARD GATE)** — explicit non-prod env authorization, safe test data/accounts, external dependency isolation, abort thresholds.
5. **Test Execution** — approved scenario run, metrics/logs/traces capture, reproducible config & tool version. *(Mark `Not executed` if no authorized env.)*
6. **Result Analysis** — percentiles, throughput, error/timeout rate, resource saturation, bottlenecks, leak/recovery checks, baseline/SLO comparison.
7. **Reporting** — mandatory 18-field Performance Assessment Report distinguishing `Confirmed (measured)` from `Hypothesis`.
8. **Follow-up** — deduplicated 10-field GitHub Issues, prioritized remediation guidance, measurable acceptance criteria, targeted retesting after human implementation.

---

## 5. Mandatory 18-Field Performance Assessment Report Template

Every completed performance assessment **must** include all 18 fields (use `Not executed` / `N/A — <reason>` honestly when unavailable; never fabricate values):

1. **Test objective and scope**
2. **Environment and infrastructure specifications** (CPU, RAM, replicas, DB/Redis/Kafka versions, network)
3. **Tool and version**
4. **Workload model** (endpoint mix, payload sizes, think time, read/write ratio)
5. **Virtual users / concurrency**
6. **Ramp-up and test duration** (including ramp-down / steady-state window)
7. **Request count** (total & per endpoint)
8. **Throughput (RPS / TPS)**
9. **Latency distribution** (`average`, `p50`, `p90`, `p95`, `p99`)
10. **Error rate and timeout rate** (by HTTP/gRPC status & error type)
11. **CPU and memory utilization** (per service/container; GC/heap trends)
12. **Database performance metrics** (query times, pool utilization, locks, `EXPLAIN` findings)
13. **Resource saturation indicators** (thread pools, connection pools, Kafka consumer lag, Redis memory, queue depth)
14. **Bottleneck analysis** (explicitly separating `Confirmed (measured)` vs. `Hypothesis`)
15. **Comparison with baseline and SLOs** (mark undefined targets as `Proposed`)
16. **Limitations and confidence level** (data volume realism, single-node caveats, mocked dependencies)
17. **Recommended remediation** (prioritized options for human engineers — no AI code edits)
18. **Follow-up GitHub Issue references**

---

## 6. Measurable Acceptance Criteria & Proposed Thresholds

Acceptance criteria must be measurable, for example:
- `p95` latency ≤ agreed threshold
- `p99` latency ≤ agreed threshold
- Error rate ≤ agreed threshold
- Throughput meets expected normal/peak workload (RPS/TPS)
- CPU and memory remain within defined capacity limits
- No sustained memory, connection, or queue leak during soak testing
- System recovers within defined window after stress and spike scenarios

**Policy:** Whenever SLO/SLA thresholds are not yet formally defined in repo docs or requirements, AI **must** propose concrete candidate values grounded in available baseline data and label them **`Proposed (pending human approval)`**.

---

## 7. Integration Across Governance Workflows

| Workflow | Performance & Reliability Touchpoint |
| :--- | :--- |
| `/workflow-code-review` | Spot potential performance regressions (N+1, loops, missing pagination, blocking WebFlux, gRPC in `@Transactional`) |
| `/workflow-architecture-review` | Assess horizontal/vertical scalability, shared-DB contention, and resource topology |
| `/workflow-performance-review` | Static JPA/DB (`database-review`), gRPC, Kafka/outbox, Redis, and memory analysis + handoff to testing |
| `/workflow-security-audit` | Identify resource exhaustion and DoS risks (unbounded queries/uploads, missing rate limits, retry storms) |
| `/workflow-progress-review` | Track performance remediation tasks and retest evidence toward `VERIFIED` |
| `/workflow-technical-debt` | Track recurring performance bottlenecks and `TD-011` baseline harness gaps |

Lifecycle: **`PROPOSED → DISCUSSION → ACCEPTED → IMPLEMENTED → VERIFIED`** (humans implement optimizations; AI coordinates retesting and verifies evidence).
