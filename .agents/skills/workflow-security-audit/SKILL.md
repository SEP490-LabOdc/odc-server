---
name: workflow-security-audit
description: >-
  Executes Workflow B (9-step Security Audit) across odc-server services, APIs, auth/RBAC,
  dependencies, secrets hygiene, Docker/Traefik, and CI/CD. Invoke with /workflow-security-audit.
---

# Workflow B: Security Audit

## Purpose
Produce an evidence-based, redacted security report grounded in OWASP Top 10, OWASP API Top 10, CWE, and verified CVE advisories without exposing credentials or modifying deployment files.

## Invocation
- Slash command: `/workflow-security-audit`
- Natural language: "Run a security audit on `api-gateway` / `payment-service` / Docker configs."

## Activation & Negative Conditions
- **Use when:** Auditing attack surfaces, auth/RBAC, PayOS webhooks, OTP, S3 uploads, secrets hygiene, Docker/Traefik, or CI/CD security.
- **Do not use when:** Performing routine style/logic code review (`/workflow-code-review`).

## Specialist Routing
- Primary: **Security Agent** (`docs/ai/agents/security-agent.md`)
- Conditional: **DevOps Agent** (Docker, Traefik, `.github/workflows/`), **Architecture Agent** (trust boundaries / `.proto`)

## Step-by-Step Procedure
1. **Identify attack surfaces:** Enumerate endpoints, WebSocket paths, gRPC services, Kafka consumers, webhooks, S3 handlers, proxy, and CI workflows in scope.
2. **Review authentication & authorization:** Check `api-gateway`, `JwtAuthenticationFilter` copies, WebSocket interceptors, `@PreAuthorize`, `Role` enum alignment, and BOLA/IDOR risks.
3. **Analyze input handling:** Inspect DTO validation, `GenericSpecification` / native queries, file upload validation, and webhook signature verification.
4. **Review dependencies:** Run `dependency-analysis` checks on scoped `pom.xml` files (never invent CVEs).
5. **Inspect sensitive data flows:** Trace PII, tokens, OTPs, payment data, and logging statements.
6. **Review configurations:** Check `application*.yml`, `docker/`, Traefik flags, Dockerfiles, and CI workflows (cite paths/keys ONLY — zero secret values).
7. **Classify vulnerabilities:** Assign Severity, Confidence, `Confirmed`/`Hypothesis`, and OWASP/CWE references (`docs/ai/context/FINDING_SCHEMA.md`).
8. **Recommend mitigations:** Provide minimal, prioritized fixes noting approval requirements and rollback impact.
9. **Produce a security report:** Output executive summary, redacted findings table, prioritized action plan, and `TECH_DEBT_REGISTER.md` follow-up items if appropriate.

## Quality Gate & Expected Output
Satisfy **Security Audit** gate in `docs/ai/architecture/QUALITY_GATES_AND_DOD.md`. Confirm ZERO secret literals appear in output.

## Stop Conditions
- Read-only workflow. Do NOT modify app, Docker, Traefik, or CI files without explicit user approval.

## Related Skills
- `security-audit`, `dependency-analysis`, `api-contract-review`, `technical-debt-management`
