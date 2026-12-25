# Canonical Evidence-Based Finding Schema

All significant findings produced by reviews, audits, performance analyses, architecture evaluations, or technical debt assessments **must** follow this schema. Never fabricate vulnerabilities, benchmarks, or test results.

## Required Fields

| Field | Values / Format |
| :--- | :--- |
| **Finding ID** | Unique within task/register (e.g., `CR-01`, `SEC-01`, `PERF-01`, `ARCH-01`, `TD-001`) |
| **Category** | `Architecture` \| `Security` \| `Performance` \| `Maintainability` \| `Reliability` \| `Testing` \| `Infrastructure` \| `Documentation` |
| **Verification Status** | `Confirmed` (backed by inspected code/config/measurement) \| `Hypothesis` (plausible static concern needing runtime verification) |
| **Severity** | `Critical` \| `High` \| `Medium` \| `Low` \| `Info` |
| **Confidence** | `High` \| `Medium` \| `Low` |
| **Affected Module** | Exact Maven module path(s) (e.g., `domain-services/payment-service`) or repo root path |
| **File Path** | Exact relative path from repo root |
| **Code Location** | Line range, class/method, YAML key, or `.proto` message name |
| **Problem Description** | Concise factual statement (NO secret values!) |
| **Impact** | Concrete technical or business consequence |
| **Recommended Solution** | Minimal, idiomatic fix preserving existing behavior where possible |
| **Estimated Complexity** | `S` (< 2h, single module) \| `M` (0.5–2d, 1–2 modules) \| `L` (3–5d, cross-module) \| `XL` (> 1w, multi-phase) |
| **Verification Strategy** | Exact test, command, measurement, perf retest, or manual check to prove resolution |
| **Lifecycle Status** | `PROPOSED` \| `DISCUSSION` \| `ACCEPTED` \| `IMPLEMENTED` *(human)* \| `VERIFIED` |
| **GitHub Issue Ref** | Published issue URL/number (e.g., `#123`) or `Pending` / `Private Advisory` |
| **Standards / Refs** | Optional: OWASP Top 10, OWASP API Top 10, CWE, CVE, `ADR-NNNN`, or `TD-NNN` |

## Compact Markdown Block Example

```markdown
### <ID>: <Short Title>
- **Category:** <...> | **Status:** Confirmed | **Severity:** High | **Confidence:** High | **Complexity:** M | **Lifecycle:** PROPOSED
- **Affected Module:** `<module>`
- **Location:** `<file/path>:<lines or symbol>`
- **Problem:** <factual description, zero secret literals>
- **Impact:** <concrete risk or cost>
- **Recommended Solution:** <minimal safe human-implemented fix>
- **Verification Strategy:** <how to prove it is fixed / retest criteria>
- **GitHub Issue Ref:** <#N | Private Advisory | Pending>
- **References:** <CWE / OWASP / ADR / TD-ID if applicable>
```
