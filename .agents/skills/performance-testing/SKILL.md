---
name: performance-testing
description: >-
  Plans, safety-gates, orchestrates (authorized non-production only), analyzes, and reports
  performance, load, stress, soak/endurance, spike, and scalability tests for odc-server using
  fit-for-purpose tools and the mandatory 18-field report without modifying application code.
---

# Performance Testing

## Purpose
Provide rigorous, reproducible, safe **Performance & Reliability Engineering** governance across `odc-server` — covering all 6 test types — while keeping performance optimization implementation strictly human-owned.

## Activation Conditions
- Establishing latency/throughput/resource baselines or evaluating SLOs/SLAs.
- Planning, executing (in explicitly authorized non-prod environments), or analyzing Performance, Load, Stress, Soak/Endurance, Spike, or Scalability tests.
- Verifying human-implemented performance optimizations via targeted retesting.

## Negative Activation Conditions
- Do NOT activate to modify application source code, DB schemas/indexes, or production configs.
- Do NOT run uncontrolled stress tests against production or generate uncontrolled traffic against external services (`PayOS`, SMTP, Firebase, S3, Gemini).

## Required Context
- `docs/ai/architecture/PERFORMANCE_AND_RELIABILITY_GOVERNANCE.md`
- `.agents/rules/performance.md`
- Target service configs (`application.yml`), routes (`api-gateway`), DB/scheduler hotspots, and any existing baseline metrics
- Explicit authorization confirming target environment, safe test data, and external-dependency isolation

## Execution Procedure
1. **Select test type(s):** Choose among *Performance*, *Load*, *Stress*, *Soak/Endurance*, *Spike*, and *Scalability* testing based on the objective.
2. **Scope & baseline:** Identify target services, APIs, critical flows, dependencies, and existing latency/throughput/resource baselines.
3. **Evaluate & select tools:** Pick only fit-for-purpose tools matching project needs and environment availability (`k6`, Apache JMeter, Gatling, Locust, `ab`/`wrk`, Prometheus, Grafana, OpenTelemetry, Jaeger, PostgreSQL `EXPLAIN` / `EXPLAIN ANALYZE`). Do **not** install all tools automatically.
4. **Design workload & acceptance criteria:** Specify virtual users/concurrency, ramp-up/down, duration, monitoring signals, and measurable thresholds (label undefined SLOs/SLAs as **`Proposed`** until human-approved).
5. **Safety Assessment (HARD GATE):** Verify target environment is explicitly authorized non-production, test data/accounts are safe, external APIs are mocked/sandboxed/isolated, and stop/abort thresholds are defined.
6. **Execute or hand off:** Only when authorized (`force_ask` guard applies to load-test CLIs and isolated `perf-tests/**` files), run reproducible scenarios and collect metrics/logs/traces/query plans. If no authorized environment exists, stop at the test plan and mark execution **`Not executed`**.
7. **Analyze & report:** Compute average, p50, p90, p95, p99 latency, RPS/TPS, error/timeout rates, CPU/memory, DB metrics, saturation, leaks/degradation, and recovery. Produce all **18 mandatory report fields** distinguishing **`Confirmed (measured)`** from **`Hypothesis (static analysis)`**.
8. **Follow up:** Draft/publish 10-field GitHub Issues for confirmed bottlenecks with measurable acceptance criteria and targeted retest instructions for after human implementation.

## Expected Output
- Test plan (if execution unauthorized/unavailable) OR completed **18-field Performance Assessment Report** (`PERFORMANCE_AND_RELIABILITY_GOVERNANCE.md`) + follow-up GitHub Issue payloads + honest execution matrix.

## Validation Checklist
- [ ] Safety Assessment verified before any traffic generation.
- [ ] Zero fabricated measurements; planned-only tests clearly labeled `Not executed`.
- [ ] Undefined thresholds explicitly labeled `Proposed`.
- [ ] Zero application code or production config modifications.

## Stop Conditions
- Stop immediately if target environment authorization is unclear, production impact is possible, external paid/live APIs are un-isolated, or error/saturation abort thresholds trigger.

## Related Skills
- `performance-analysis`, `database-review`, `github-governance-publishing`, `workflow-performance-testing`
