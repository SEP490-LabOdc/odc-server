# AI Agent Infrastructure Maintenance Guide

Keep the agent engineering setup accurate, fast, and aligned with `odc-server` as the codebase evolves.

## 1. Routine Health Check

Run after any change to `AGENTS.md`, `.agents/`, `docs/ai/`, or `.github/`:

```bash
./.agents/scripts/validate-architecture.sh
./.agents/scripts/secret-scan.sh --changed
```

## 2. Keeping Knowledge Fresh

| Trigger Event | Files to Update |
| :--- | :--- |
| Service added / removed / port or DB changed | `docs/ai/architecture/PROJECT_OVERVIEW.md`, `CONTEXT_ENGINEERING_GUIDE.md`, `.github/ISSUE_TEMPLATE/*.yml`, `.github/pull_request_template.md` |
| Role enum or shared `Base*` class changed | `docs/ai/architecture/CODING_CONVENTIONS_AND_INVARIANTS.md`, `.agents/rules/security.md` or `coding-conventions.md` |
| Significant architectural choice made | New `docs/ai/decisions/ADR-NNNN-*.md` + update `docs/ai/decisions/README.md` |
| Previous ADR reversed | Mark old ADR `Superseded by ADR-XXXX` (never delete/overwrite) + add new ADR |
| Debt item discovered or resolved | `docs/ai/technical-debt/TECH_DEBT_REGISTER.md` (+ `REFACTORING_ROADMAP.md` if sequencing changes) |
| CI/CD or `.coderabbit.yaml` changed | `docs/ai/architecture/CI_CD_AND_AUTOMATION.md` |

## 3. Adding a New Skill or Rule

- **New skill:** Create `.agents/skills/<lowercase-hyphenated-name>/SKILL.md` with YAML `name` (matching directory) and third-person `description`, plus the standard headings (`9` for core skills, `8` for workflow skills). Add it to `docs/ai/guides/SKILL_CATALOG.md`.
- **New rule:** Keep it concise under `.agents/rules/<topic>.md` and avoid duplicating `AGENTS.md`. Verify total rules stay well below Antigravity's `20,000`-token rules budget (and `AGENTS.md` stays `< 24,000` bytes).
- **Hooks:** Edit `.agents/hooks.json` / `.agents/hooks/*.sh` only for fast, deterministic, idempotent checks. Always preserve camelCase protojson output and `continuationActive` loop protection in `Stop`. Note that `.agents/hooks/*.sh` target Unix shells (`sh`/`bash` + `python3`); Windows contributors require POSIX/WSL support.

## 4. What NOT to Do

- Do NOT recreate a duplicate `.agent/` directory or deprecated `.agents/workflows/*.md` files.
- Do NOT put heavy Maven builds inside `PreToolUse` / `PostToolUse` hooks (use `.agents/scripts/targeted-maven-check.sh` on demand instead).
- Do NOT promote unverified hypotheses into `PROJECT_OVERVIEW.md` or commit scratch files/secrets.
