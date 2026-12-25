---
name: workflow-performance-testing
description: >-
  Executes the 8-step empirical Performance & Reliability Engineering workflow (Scope -> Baseline ->
  Test Planning -> Safety Assessment -> Test Execution -> Result Analysis -> 18-field Report ->
  Follow-up GitHub Issues). Invoke with /workflow-performance-testing.
---

# Workflow: Performance Testing

## Purpose
Plan, safety-gate, orchestrate (authorized non-production only), analyze, and report **Performance, Load, Stress, Soak/Endurance, Spike, and Scalability** tests for `odc-server` — never modifying application code or running uncontrolled tests against production.

> **Core principle:** *"AI measures, analyzes, tests, and governs performance. Humans implement performance improvements."*

## Invocation
- Slash command: `/workflow-performance-testing`
- Natural language: "Plan a load/stress/soak/spike test for `payment-service` / analyze k6 results / retest PR #N."

## Activation & Negative Conditions
- **Use when:** Establishing baselines, designing/running approved non-prod performance tests, evaluating SLOs/SLAs, analyzing bottlenecks, or retesting human optimizations.
- **Do not use when:** Asked to optimize application source code, modify prod configs/DBs, or run uncontrolled tests against production or live external services.

## Lifecycle Alignment
Operates in **`PROPOSED`** (discovery/baseline issues), **`DISCUSSION`** (proposed SLO thresholds), and **`VERIFIED`** (targeted retest after human `IMPLEMENTED` optimization). Full lifecycle: `PROPOSED → DISCUSSION → ACCEPTED → IMPLEMENTED → VERIFIED`.

## Specialist Routing
- Primary: **Performance Reviewer** (`docs/ai/agents/performance-reviewer.md`)
- Coordination & guarded execution: **Engineering Orchestrator** (`docs/ai/agents/orchestrator.md`, `force_ask` enforced for `perf-tests/**` and load-test CLIs)
- Conditional: **Architecture Reviewer** (scalability limits), **Quality Reviewer** (acceptance criteria verification), **Technical Debt Manager** (recurring bottlenecks)
- Publishing: **GitHub Coordinator** (`docs/ai/agents/github-coordinator.md`)

## 8-Step Procedure
1. **Scope Definition:** Identify target services, APIs, critical business flows, test environment specs, dependencies, and external integrations (`PayOS`, SMTP, Firebase, S3, Gemini).
2. **Baseline Assessment:** Collect existing metrics/logs/traces/query plans (`EXPLAIN ANALYZE` non-prod) and inspect architecture/infra to establish baseline latency, throughput, and resource usage.
3. **Test Planning:** Select test type(s) (*Performance*, *Load*, *Stress*, *Soak/Endurance*, *Spike*, *Scalability*) and fit-for-purpose tool(s) (`k6`, JMeter, Gatling, Locust, `ab`/`wrk`, Prometheus, Grafana, OpenTelemetry, Jaeger). Define workload model, concurrency/VUs, ramp-up/down, duration, monitoring, and measurable thresholds (**label undefined SLOs `Proposed`**).
4. **Safety Assessment (HARD GATE):** Verify target environment is explicitly authorized non-production, confirm safe test data/accounts, isolate external dependencies, set abort thresholds, and prevent unintended production impact.
5. **Test Execution:** Run approved scenarios (isolated scripts under `perf-tests/**` only when authorized; `force_ask` applies). Collect metrics, logs, traces, exact tool version, and test config for reproducibility. *If no authorized environment is available, stop here and report execution `Not executed`.*
6. **Result Analysis:** Analyze average, p50, p90, p95, p99 latency, RPS/TPS, error/timeout rates, CPU/memory, DB metrics, saturation, leaks/degradation, recovery, and baseline/SLO comparison.
7. **Reporting:** Produce the mandatory **18-field Performance Assessment Report** (`docs/ai/architecture/PERFORMANCE_AND_RELIABILITY_GOVERNANCE.md`), distinguishing confirmed bottlenecks (`Confirmed (measured)`) from suspected causes (`Hypothesis`).
8. **Follow-up:** Deduplicate open+closed issues and publish 10-field GitHub Issues (`github-governance-publishing`) for confirmed problems with measurable acceptance criteria, prioritized remediation guidance, and targeted retesting criteria after human implementation.

## Quality Gate & Expected Output
Satisfy **Performance Testing** gate in `docs/ai/architecture/QUALITY_GATES_AND_DOD.md`. Zero fabricated measurements; planned-only tests explicitly marked `Not executed`.

## Stop Conditions
- Stop immediately if environment authorization is missing, production impact is possible, external live services are un-isolated, or abort thresholds trigger. Never modify application source code.

## Related Skills
- `performance-testing`, `performance-analysis`, `database-review`, `architecture-review`, `technical-debt-management`, `github-governance-publishing`
