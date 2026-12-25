# Workflow Catalog & Invocation Guide

> **Antigravity Platform Note:** Legacy `.agents/workflows/*.md` / `.agent/workflows/*.md` files are deprecated in this version of Google Antigravity. All **9 governance workflows** are implemented natively as Skills under `.agents/skills/workflow-*/SKILL.md` for slash-command invocation (`/<name>`) and progressive disclosure.

All workflows follow the canonical lifecycle:
**`PROPOSED → DISCUSSION → ACCEPTED → IMPLEMENTED → VERIFIED`**
*(AI governs analysis, planning, reviews, empirical testing in authorized non-prod environments, and verification. **Only humans implement application changes and merge PRs.**)*

## 1. Active Governance Workflows (9)

| Workflow | Skill Path | Slash Command | Flow | Primary Roles |
| :--- | :--- | :--- | :--- | :--- |
| **Requirement Analysis** | [workflow-requirement-analysis](../../../.agents/skills/workflow-requirement-analysis/SKILL.md) | `/workflow-requirement-analysis` | Requirement → Analysis → Clarification → Acceptance Criteria → GitHub Issues | Product Analyst, Business Analyst, GitHub Coordinator |
| **Task Planning** | [workflow-task-planning](../../../.agents/skills/workflow-task-planning/SKILL.md) | `/workflow-task-planning` | Issues → Dependency Analysis → Task Breakdown → Prioritization → GitHub Publishing | Planner, Architecture Reviewer, Quality Reviewer, GitHub Coordinator |
| **Code Review** | [workflow-code-review](../../../.agents/skills/workflow-code-review/SKILL.md) | `/workflow-code-review` | PR → Diff Analysis → Specialist Reviews → Consolidation → GitHub Review (`COMMENT`/`REQUEST_CHANGES`) → Follow-up Issues | Code Reviewer (+ domain reviewers), GitHub Coordinator |
| **Security Audit** | [workflow-security-audit](../../../.agents/skills/workflow-security-audit/SKILL.md) | `/workflow-security-audit` | Security Assessment → Evidence Collection → Severity Classification → GitHub Issues → Remediation Guidance | Security Reviewer (+ Architecture/Perf), GitHub Coordinator |
| **Architecture Review** | [workflow-architecture-review](../../../.agents/skills/workflow-architecture-review/SKILL.md) | `/workflow-architecture-review` | Architecture Assessment → Trade-off Analysis → ADR Proposal → Follow-up Issues | Architecture Reviewer (+ Perf/Security), GitHub Coordinator |
| **Technical Debt** | [workflow-technical-debt](../../../.agents/skills/workflow-technical-debt/SKILL.md) | `/workflow-technical-debt` | Debt Discovery → Classification → Prioritization → GitHub Issues → Roadmap Update | Technical Debt Manager (+ domain reviewers), GitHub Coordinator |
| **Progress Review** | [workflow-progress-review](../../../.agents/skills/workflow-progress-review/SKILL.md) | `/workflow-progress-review` | Open Issues → Task Status → Blockers → Verification Evidence → Recommended Next Tasks | Orchestrator, Quality Reviewer, Technical Debt Manager, GitHub Coordinator |
| **Performance Review** | [workflow-performance-review](../../../.agents/skills/workflow-performance-review/SKILL.md) | `/workflow-performance-review` | Hot Paths → DB/JPA → gRPC/Kafka → Resources → Measurement Plan → GitHub Issues | Performance Reviewer (+ Arch/Security), GitHub Coordinator |
| **Performance Testing** | [workflow-performance-testing](../../../.agents/skills/workflow-performance-testing/SKILL.md) | `/workflow-performance-testing` | Scope → Baseline → Plan → Safety Gate → Execute (Auth Non-Prod) → Analyze → 18-Field Report → Follow-up Issues | Performance Reviewer, Orchestrator, Quality Reviewer, GitHub Coordinator |

## 2. Retired Workflows (Migration Map)

| Legacy Workflow | Disposition | Replacement |
| :--- | :--- | :--- |
| `workflow-feature-development` | **Retired** (implementation removed) | `/workflow-requirement-analysis` + `/workflow-task-planning` (humans implement) |
| `workflow-refactoring` | **Retired** (execution removed) | `/workflow-task-planning` (`refactoring-planning` 8-field proposal) + `/workflow-code-review` |
| `workflow-tech-debt-assessment` | **Renamed / Upgraded** | `/workflow-technical-debt` (adds GitHub Issue publishing & perf debt tracking) |

## 3. Shared Output Standards
- Findings format: [FINDING_SCHEMA.md](../context/FINDING_SCHEMA.md)
- Handoff format: [HANDOFF_TEMPLATE.md](../context/HANDOFF_TEMPLATE.md)
- Completion gates: [QUALITY_GATES_AND_DOD.md](../architecture/QUALITY_GATES_AND_DOD.md)
- GitHub publishing rules: [GITHUB_GOVERNANCE_AND_REVIEW_POLICY.md](../architecture/GITHUB_GOVERNANCE_AND_REVIEW_POLICY.md)
- Performance testing rules: [PERFORMANCE_AND_RELIABILITY_GOVERNANCE.md](../architecture/PERFORMANCE_AND_RELIABILITY_GOVERNANCE.md)
