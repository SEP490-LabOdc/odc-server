---
description: Security governance rules covering OWASP Top 10, OWASP API Security Top 10, DoS/resource exhaustion, secrets hygiene, and redacted issue publishing.
---

# Security Rules

- **Standards:** Anchor security reviews in OWASP Top 10, OWASP API Security Top 10, CWE, and verified CVE advisories (never fabricate CVEs).
- **Zero secret exposure:** Never read out, echo, print, commit, or embed actual passwords, private keys, API keys, webhook checksum keys, JWT secrets, Firebase credentials, or tokens in issues, PRs, docs, logs, or reports. Cite file path, line/key name, and category only.
- **No auto-remediation:** Never modify application source, security configs, Docker/Traefik files, or CI workflows to fix a finding. Publish a redacted GitHub Issue with remediation recommendations (for active exploitable `Critical`/`High` exposures, flag for **private disclosure / GitHub Security Advisories** instead of a public issue).
- **Authentication & authorization:**
  - Review both `api-gateway` (`JwtAuthenticationManager`, `SecurityContextRepository`) and downstream `JwtAuthenticationFilter` / `@PreAuthorize` rules against `com.odc.common.constant.Role` (`SYSTEM_ADMIN`, `LAB_ADMIN`, `SUPERVISOR`, `USER`, `COMPANY`, `MENTOR`, `TALENT`, `SYSTEM`).
  - Check for BOLA/IDOR on UUID endpoints (`payment-service`, `project-service`, `company-service`, `file-service`, `user-service`) and WebSocket auth in `notification-service`.
- **Sensitive & reliability flows:** Review PayOS webhook signature verification and wallet/disbursement mutations (`payment-service`), OTP verification/rate-limiting (`email-service`, `user-service`), S3 uploads (`file-service`), SQL/JPQL (`GenericSpecification`), and **resource exhaustion / DoS risks** (unbounded queries, missing rate limits, upload sizes, event-loop blocking, retry storms).
- **Infrastructure & CI/CD:** Flag hardcoded defaults, insecure proxy flags (e.g., Traefik `api.insecure=true`), unpinned GitHub Action refs, and overly broad container permissions as findings.
- **Classification:** Every finding must include **Severity** (`Critical`/`High`/`Medium`/`Low`/`Info`), **Confidence** (`High`/`Medium`/`Low`), and `Confirmed` vs. `Hypothesis` per `docs/ai/context/FINDING_SCHEMA.md`.
- **Sensitive files:** Never write to `.env`, `.env.*` (except `.env.example`), `firebase-service-account.json`, `acme.json`, `*.pem`, `*.key`, `*.p12`, or `*.jks`.
