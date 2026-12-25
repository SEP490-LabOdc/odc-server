# AI Engineering Governance Infrastructure Maintenance Guide

Keep the governance-only setup accurate, enforceable, token-efficient, and aligned with `odc-server` as the codebase evolves.

## 1. Routine Health Check

Run after any change to `AGENTS.md`, `.agents/`, `docs/ai/`, or `.github/`:

```bash
./.agents/scripts/validate-architecture.sh
./.agents/scripts/secret-scan.sh --changed
```

`validate-architecture.sh` verifies:
- `AGENTS.md` size (`< 24,000` bytes) and rules bundle (`< 20,000` est. tokens).
- `.agents/hooks.json` schema and dry-runs for governance allowlist, `APPROVE`/`merge` blocking, dynamic commit diff check, load-test gating, and `Stop` gate.
- All 18 core + 9 workflow skills (YAML frontmatter, required headings, lifecycle string, 0 retired skills).
- All 11 governance agent specs (9 read-only `enable_write_tools: false`, 1 `gh`-only `github-coordinator`, 0 retired agents).
- Zero stale retired implementation references across active governance files.
- Valid YAML in `.github/ISSUE_TEMPLATE/*.yml` and valid relative markdown links.

## 2. Keeping Knowledge Fresh

| Trigger Event | Governance Files to Update |
| :--- | :--- |
| Service added / removed / port or DB changed | `docs/ai/architecture/PROJECT_OVERVIEW.md`, `CONTEXT_ENGINEERING_GUIDE.md`, `.github/ISSUE_TEMPLATE/*.yml`, `.github/pull_request_template.md` |
| Role enum or shared `Base*` class changed | `docs/ai/architecture/CODING_CONVENTIONS_AND_INVARIANTS.md`, `.agents/rules/security.md` or `coding-conventions.md` |
| Significant architectural choice made | New `docs/ai/decisions/ADR-NNNN-*.md` + update `docs/ai/decisions/README.md` |
| Previous ADR reversed | Mark old ADR `Superseded by ADR-XXXX` (never delete/overwrite) + add new ADR |
| Debt or recurring perf bottleneck discovered/verified | `docs/ai/technical-debt/TECH_DEBT_REGISTER.md` (+ `REFACTORING_ROADMAP.md`) + GitHub Issue |
| CI/CD or `.coderabbit.yaml` changed | `docs/ai/architecture/CI_CD_AND_AUTOMATION.md` |
| Baseline SLOs or perf harness established | `docs/ai/architecture/PERFORMANCE_AND_RELIABILITY_GOVERNANCE.md` + `TD-011` |

## 3. Adding a New Skill or Rule

- **New skill:** Create `.agents/skills/<lowercase-hyphenated-name>/SKILL.md` with YAML `name` and `description`, plus standard headings (`9` for core skills, `8` for workflow skills + lifecycle string). Update `SKILL_CATALOG.md`, `WORKFLOW_CATALOG.md` (if workflow), and `validate-architecture.sh`.
- **New rule:** Keep concise under `.agents/rules/<topic>.md` and avoid duplicating `AGENTS.md`. Verify aggregate rules stay comfortably below `20,000` est. tokens.
- **Hooks:** Edit `.agents/hooks.json` / `.agents/hooks/*.sh` only with explicit approval (`force_ask`). Preserve camelCase protojson I/O, governance allowlist parity across `pre-edit`, `pre-command`, and `stop`, and `continuationActive` loop protection.

## 4. What NOT to Do

- Do NOT grant application write access to any agent or re-enable `safe-refactoring` / implementation workflows.
- Do NOT claim local hooks enforce server-side GitHub rules (`TD-010`).
- Do NOT recreate a duplicate `.agent/` directory or deprecated `.agents/workflows/*.md` files.
- Do NOT put heavy Maven builds or load tests inside lifecycle hooks.
- Do NOT commit scratch files, real credentials, or unverified hypotheses as stable facts.
