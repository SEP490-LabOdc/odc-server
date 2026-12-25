# Technical Debt Management Process

## 1. Categories
`Architecture` | `Security` | `Performance` | `Maintainability` | `Reliability` | `Testing` | `Infrastructure` | `Documentation`

## 2. Prioritization Formula

Score every debt item transparently on a 1–5 scale:
- **Risk (`R`, 1–5):** Likelihood & blast radius of outage, security incident, or data corruption if unaddressed.
- **Impact (`I`, 1–5):** Developer friction, bug frequency, or operational cost saved once resolved.
- **Dependency Weight (`D`, 0–3):** Number of other tasks/services unblocked (`0` = standalone, `3` = blocks multiple roadmap items).
- **Effort (`E`, 1.5–5):** Complexity (`S=1.5`, `M=2.0`, `L=3.5`, `XL=5.0`).

```text
Priority Score = (R * 3 + I * 2 + D) / E
```

| Tier | Score Range | Action Window |
| :--- | :--- | :--- |
| **P0 (Critical)** | ≥ 12.0 (or any Critical security exposure) | Immediate approval & remediation |
| **P1 (High)** | 7.5 – 11.9 | Next planned hardening sprint |
| **P2 (Medium)** | 4.0 – 7.4 | Opportunistic dedicated refactoring slice |
| **P3 (Low)** | < 4.0 | Backlog / bundle with adjacent approved work |

## 3. Status Lifecycle
`Open` → `Triaged` → `Planned` → `In Progress` → `Verified` → `Closed` (or `Deferred` with documented rationale).

## 4. Required Fields
Every entry in [TECH_DEBT_REGISTER.md](TECH_DEBT_REGISTER.md) must record:
Unique ID (`TD-NNN`), Category, Affected Module, Description, Evidence (file paths / locations, **zero secret literals**), Severity, Impact, Recommended Action, Estimated Complexity, Dependencies, and Status.

## 5. Governance
- Setup tasks and unrelated feature PRs **log** debt items; they do **not** opportunistically fix them.
- Moving an item to `In Progress` requires an 8-field refactoring brief (see `.agents/rules/refactoring-safety.md`) and explicit approval for major items.
