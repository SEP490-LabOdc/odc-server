---
name: security-audit
description: >-
  Audits odc-server application code, auth/RBAC, APIs, webhooks, S3 uploads, DoS/resource
  exhaustion risks, gRPC/Kafka boundaries, secrets hygiene, Docker/Traefik, and CI/CD against
  OWASP Top 10, OWASP API Top 10, CWE, and CVE. Read-only; routes findings to redacted Issues.
---

# Security Audit

## Purpose
Identify verifiable security and resilience risks in `odc-server` with redacted evidence, severity/confidence ratings, and prioritized remediation recommendations — without auto-remediating or exposing secrets.

## Activation Conditions
- Reviewing authentication, JWT, RBAC, WebSocket auth, or `api-gateway` filters.
- Auditing `payment-service` (PayOS webhooks, wallet/disbursements), `email-service` (OTP), or `file-service` (S3 uploads).
- Checking **resource exhaustion / denial-of-service (DoS) risks**, secrets hygiene, dependencies, Docker/Traefik, or CI/CD workflows.

## Negative Activation Conditions
- Do NOT activate for documentation typos or pure cosmetic reviews.
- Do NOT modify application code, Docker, Traefik, or CI files to fix findings.

## Required Context
- `.agents/rules/security.md` and `.agents/rules/governance-boundaries.md`
- `docs/ai/context/FINDING_SCHEMA.md`
- `docs/ai/architecture/PROJECT_OVERVIEW.md` (attack surface & route map)
- Target files only (read-only; NEVER dump secret file contents)

## Execution Procedure
1. Map attack surfaces: REST routes (`api-gateway`), WebSocket (`/ws`, `/ws-native`), gRPC servers, Kafka consumers, PayOS webhooks, S3 endpoints, Docker/Traefik, CI/CD.
2. Audit **AuthN/AuthZ**: verify `JwtAuthenticationManager`, all 9 `JwtAuthenticationFilter` copies, `@PreAuthorize`/role checks against `com.odc.common.constant.Role`, and WebSocket interceptors (`notification-service`).
3. Check **OWASP Top 10 / API Top 10**: BOLA/IDOR on UUID endpoints, mass assignment on DTOs, injection in `GenericSpecification`/native queries, SSRF, missing rate limiting (auth/OTP), webhook signature verification, unsafe file uploads.
4. Check **Resource Exhaustion / DoS**: unbounded pagination/queries, large upload payloads, missing timeouts/circuit breakers, retry storms, WebFlux event-loop blocking.
5. Check **Secrets & Configs** (redacted!): detect non-placeholder credentials, insecure flags (`api.insecure: true`), weak defaults, and overly broad Actuator exposure. Run `./.agents/scripts/secret-scan.sh` if scanning changed files.
6. Check **Dependencies & Deployment**: inspect `pom.xml` versions, `Dockerfile` runtime user/downloads, and unpinned GitHub Action refs. Report only verified advisories — NEVER invent CVEs.
7. Classify each finding with Severity, Confidence, `Confirmed`/`Hypothesis`, and OWASP/CWE/CVE refs. Route standard findings to redacted GitHub Issues (`github-governance-publishing`) and flag active exploitable `Critical`/`High` exposures for **private disclosure / GitHub Security Advisories**.

## Expected Output
- Redacted security report per `docs/ai/context/FINDING_SCHEMA.md`, prioritized remediation recommendations, issue vs. private-advisory routing, and handoff block (`HANDOFF_TEMPLATE.md`).

## Validation Checklist
- [ ] ZERO real passwords, tokens, keys, hashes, or secret literals appear anywhere in output.
- [ ] Every finding has Severity, Confidence, and `Confirmed`/`Hypothesis` status.
- [ ] DoS/resource-exhaustion risks checked; zero app/infra files modified.

## Stop Conditions
- Stop immediately and notify the repository owner privately if an active exposed credential or live critical breach indicator is found (never publish secret values in a public issue).

## Related Skills
- `dependency-analysis`, `api-contract-review`, `code-review`, `github-governance-publishing`, `workflow-security-audit`
