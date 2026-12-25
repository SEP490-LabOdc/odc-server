---
name: workflow-security-audit
description: >-
  Executes the Security Audit governance workflow (Security Assessment -> Evidence Collection ->
  Severity Classification -> GitHub Issues -> Remediation Recommendations). Invoke with
  /workflow-security-audit.
---

# Workflow: Security Audit

## Purpose
Produce an evidence-based, redacted security and resource-exhaustion assessment grounded in OWASP Top 10, OWASP API Top 10, CWE, and verified CVE advisories — publishing redacted GitHub Issues without auto-remediating or exposing secrets.

## Invocation
- Slash command: `/workflow-security-audit`
- Natural language: "Run a security audit on `api-gateway` / `payment-service` / Docker configs."

## Activation & Negative Conditions
- **Use when:** Auditing auth/RBAC, BOLA, PayOS webhooks, OTP, S3 uploads, DoS/resource exhaustion, secrets hygiene, Docker/Traefik, or CI/CD security.
- **Do not use when:** Asked to modify app, Docker, Traefik, or CI configs directly to fix findings.

## Lifecycle Alignment
Creates findings at **`PROPOSED`** and tracks human fixes through **`VERIFIED`**. Full lifecycle: `PROPOSED → DISCUSSION → ACCEPTED → IMPLEMENTED → VERIFIED`.

## Specialist Routing
- Primary: **Security Reviewer** (`docs/ai/agents/security-reviewer.md`)
- Conditional: **Architecture Reviewer** (trust boundaries / `.proto` / CI topology), **Performance Reviewer** (resource exhaustion / DoS load vectors)
- Publishing: **GitHub Coordinator** (`docs/ai/agents/github-coordinator.md`)

## Step-by-Step Procedure
1. **Security assessment:** Map attack surfaces (REST, WebSocket, gRPC, Kafka, PayOS, OTP, S3, Docker/Traefik, CI/CD).
2. **Evidence collection:** Inspect auth/RBAC (`Role` enum), BOLA/IDOR, input handling, DoS/resource-exhaustion risks, dependencies (`dependency-analysis`), and config/secrets hygiene (**file path & key name ONLY — zero secret literals**).
3. **Severity classification:** Assign Severity (`Critical`/`High`/`Medium`/`Low`/`Info`), Confidence (`High`/`Medium`/`Low`), `Confirmed`/`Hypothesis`, and OWASP/CWE/CVE refs (`FINDING_SCHEMA.md`).
4. **GitHub Issues (or private advisory):** Deduplicate open+closed issues and publish redacted 10-field issues (`github-governance-publishing`). For active exploitable `Critical`/`High` exposures, **do not** open a public issue — recommend private disclosure / GitHub Security Advisories instead.
5. **Remediation recommendations:** Provide prioritized, minimal, safe mitigation guidance and verification criteria for human engineers (plus `TECH_DEBT_REGISTER.md` cross-references).

## Quality Gate & Expected Output
Satisfy **Security Audit** and **GitHub Issue Publishing (5-point)** gates in `docs/ai/architecture/QUALITY_GATES_AND_DOD.md`. Confirm ZERO secret literals appear anywhere.

## Stop Conditions
- Read-only workflow. Never auto-remediate findings or publish real credentials/tokens/keys to GitHub.

## Related Skills
- `security-audit`, `dependency-analysis`, `api-contract-review`, `github-governance-publishing`, `technical-debt-management`
