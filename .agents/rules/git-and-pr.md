---
description: Git workflow, Conventional Commits scopes for odc-server, PR hygiene, and CodeRabbit coordination rules.
---

# Git & Pull Request Rules

- **No unauthorized remote writes:** Never run `git push`, `gh pr create`, `gh pr merge`, `gh release create`, `git reset --hard`, or deployment commands without explicit user authorization.
- **Commit message convention:** Follow `<type>(<scope>): <imperative description>` (adapted from `project-docs/generated-docs/COMMIT-CONVENTION.md` to actual `odc-server` modules):
  - **Types:** `feat`, `fix`, `docs`, `style`, `refactor`, `test`, `chore`, `perf`, `ci`, `build`, `revert`.
  - **Actual scopes:** `user-service`, `company-service`, `checklist-service`, `project-service`, `payment-service`, `notification-service`, `operation-service`, `api-gateway`, `eureka-server`, `config-server`, `email-service`, `file-service`, `odc-common`, `odc-common-lib`, `odc-parent`, `docker`, `ci`, `ai`, `docs`.
  - **Description:** English, imperative verb, lowercase start, no trailing period, concise (≤ 50–72 chars).
- **Pull request discipline:**
  - Use `.github/pull_request_template.md` for all PR descriptions.
  - Keep PRs focused on a single cohesive goal; separate refactoring PRs from feature PRs.
  - Include exact validation status (`Passed` / `Failed` / `Not executed` / `Not applicable`).
- **CodeRabbit coordination:** `.coderabbit.yaml` runs automatically on PRs for Build check, Code quality, and Best practices. Do not spend review bandwidth repeating CodeRabbit's basic formatting/enum reminders; prioritize cross-service contracts, security, performance, architecture, and behavioral regressions.
- **Temporary files:** Never stage `target/`, `*.log`, `.env`, `firebase-service-account.json`, scratch outputs, or unrelated IDE files.
