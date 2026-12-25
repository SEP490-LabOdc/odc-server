---
description: Security governance rules covering OWASP Top 10, OWASP API Security Top 10, JWT/RBAC, secrets hygiene, and deployment security.
---

# Security Rules

- **Standards:** Anchor security reviews in OWASP Top 10, OWASP API Security Top 10, CWE, and CVE (for dependency advisories).
- **Zero secret exposure:** Never read out, echo, print, commit, or embed actual passwords, private keys, API keys, webhook checksum keys, JWT secrets, Firebase credentials, or tokens in code, configs, docs, tests, or reports. Cite only file path, line/key name, and finding category.
- **Authentication & authorization:**
  - Verify both `api-gateway` (`JwtAuthenticationManager`, `SecurityContextRepository`) and downstream service `JwtAuthenticationFilter` / `@PreAuthorize` rules against the actual `com.odc.common.constant.Role` enum (`SYSTEM_ADMIN`, `LAB_ADMIN`, `SUPERVISOR`, `USER`, `COMPANY`, `MENTOR`, `TALENT`, `SYSTEM`).
  - Check for Broken Object Level Authorization (BOLA/IDOR) whenever endpoints accept entity IDs (`UUID`), especially in `payment-service`, `project-service`, `company-service`, `file-service`, and `user-service`.
  - Protect WebSocket handshakes/channels in `notification-service` (`AuthHandshakeInterceptor`, `AuthChannelInterceptor`).
- **Sensitive flows:** Scrutinize PayOS webhook signature verification and wallet/disbursement mutations (`payment-service`), OTP verification/rate-limiting (`email-service`, `user-service`), S3 presigned/upload validation (`file-service`), and SQL/JPQL construction (`GenericSpecification`).
- **Infrastructure & CI/CD:** Flag hardcoded defaults, insecure flags (e.g., Traefik `api.insecure=true`, `default` credentials in compose/properties), unpinned GitHub Action refs, and overly broad container permissions as findings. Do not modify deployment files without explicit approval.
- **Finding classification:** Every security finding must include **Severity** (`Critical`/`High`/`Medium`/`Low`/`Info`) and **Confidence** (`High`/`Medium`/`Low`), plus `Confirmed` vs. `Hypothesis` status using `docs/ai/context/FINDING_SCHEMA.md`.
- **Sensitive files:** Never write to `.env`, `.env.*` (except `.env.example`), `firebase-service-account.json`, `acme.json`, `*.pem`, `*.key`, `*.p12`, or `*.jks`.
