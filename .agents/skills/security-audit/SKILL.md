---
name: security-audit
description: >-
  Audits odc-server application code, auth/RBAC, APIs, webhooks, S3 uploads, gRPC/Kafka boundaries,
  secrets hygiene, Docker/Traefik, and CI/CD against OWASP Top 10, OWASP API Top 10, CWE, and CVE.
  Use for security reviews, vulnerability assessments, and hardening plans.
---

# Security Audit

## Purpose
Identify verifiable security risks in `odc-server` with redacted evidence, severity/confidence ratings, and prioritized mitigations.

## Activation Conditions
- Reviewing authentication, JWT, RBAC, WebSocket auth, or `api-gateway` filters.
- Auditing `payment-service` (PayOS webhooks, wallet/disbursement mutations), `email-service` (OTP), or `file-service` (S3 uploads).
- Auditing Docker, Traefik, `.github/workflows/`, configs, or dependencies for security posture.

## Negative Activation Conditions
- Do NOT activate for purely cosmetic refactors, documentation typos, or performance benchmarking with no security boundary changes.

## Required Context
- `.agents/rules/security.md`
- `docs/ai/context/FINDING_SCHEMA.md`
- `docs/ai/architecture/PROJECT_OVERVIEW.md` (attack surface & route map)
- Target files only (NEVER dump secret file contents)

## Execution Procedure
1. Map attack surfaces: REST routes (`api-gateway`), WebSocket (`/ws`, `/ws-native`), gRPC servers, Kafka consumers, PayOS webhooks, S3 endpoints, Docker/Traefik, CI/CD.
2. Audit **AuthN/AuthZ**: verify `JwtAuthenticationManager`, all 9 `JwtAuthenticationFilter` copies, `@PreAuthorize`/role checks against `com.odc.common.constant.Role`, and WebSocket interceptors (`notification-service`).
3. Check **OWASP Top 10 / API Top 10**: BOLA/IDOR on UUID endpoints, mass assignment on DTOs, injection in `GenericSpecification`/native queries, SSRF, missing rate limiting (auth/OTP), webhook signature verification, unsafe file uploads.
4. Check **Secrets & Configs** (redacted!): detect non-placeholder credentials, insecure flags (`api.insecure: true`), weak defaults, and overly broad Actuator exposure. Run `./.agents/scripts/secret-scan.sh` if scanning changed files.
5. Check **Dependencies & Deployment**: inspect `pom.xml` versions, `Dockerfile` runtime user/downloads, and unpinned GitHub Action refs. Report only verified advisories — NEVER invent CVEs.
6. Classify each finding with Severity, Confidence, `Confirmed`/`Hypothesis`, and OWASP/CWE reference.

## Expected Output
- Redacted security report formatted per `docs/ai/context/FINDING_SCHEMA.md` + prioritized remediation roadmap + handoff block (`HANDOFF_TEMPLATE.md`).

## Validation Checklist
- [ ] ZERO real passwords, tokens, keys, hashes, or secret literals appear anywhere in output.
- [ ] Every finding has Severity, Confidence, and `Confirmed`/`Hypothesis` status.
- [ ] Deployment/security files were NOT modified without explicit approval.

## Stop Conditions
- Stop immediately and notify the user if an active exposed credential or live critical breach indicator is found (do not copy the credential value).

## Related Skills
- `dependency-analysis`, `api-contract-review`, `code-review`, `technical-debt-management`
