---
description: Git workflow, Conventional Commits scopes, governance PR publishing, hard-prohibited GitHub actions, and CodeRabbit coordination for odc-server.
---

# Git & Pull Request Rules

- **Autonomous GitHub governance publishing (permitted when quality gates pass):**
  - Creating/commenting on GitHub Issues (`gh issue create/comment/edit` after open+closed duplicate check and 5-point gate).
  - Posting PR comments and `COMMENT` / `REQUEST_CHANGES` reviews (`gh pr comment`, `gh pr review --comment`, `gh pr review --request-changes` after 6-point gate).
  - Creating governance-only branches, committing/pushing governance-only files, and opening clearly labeled governance-only PRs (`gh pr create --label documentation ...`) with zero application code changes.
- **Hard-prohibited Git/GitHub operations (never permitted):**
  - Committing or pushing any application code, tests, POMs, schemas, Docker/Traefik configs, or CI workflows.
  - Creating implementation PRs.
  - Pushing directly to `main`/`master` or force-pushing (`--force`, `-f`, `--force-with-lease`).
  - Running `gh pr review --approve` (or `-a`), `gh pr merge`, `gh release create`, `gh release delete`, `docker push`, or remote deploys without human ownership.
- **Guarded operations (require explicit approval):** `git reset --hard`, `git clean -f`, recursive `rm -r`, `ssh`/`scp`, `sudo`, arbitrary mutating `gh api` calls, and destructive Docker cleanup.
- **Commit message convention:** Follow `<type>(<scope>): <imperative description>` (actual modules only):
  - **Types:** `feat`, `fix`, `docs`, `style`, `refactor`, `test`, `chore`, `perf`, `ci`, `build`, `revert`.
  - **Scopes:** `user-service`, `company-service`, `checklist-service`, `project-service`, `payment-service`, `notification-service`, `operation-service`, `api-gateway`, `eureka-server`, `config-server`, `email-service`, `file-service`, `odc-common`, `odc-common-lib`, `odc-parent`, `docker`, `ci`, `ai`, `docs`, `perf-tests`.
  - **Description:** English, imperative verb, lowercase start, no trailing period, concise (≤ 72 chars).
- **Pull request discipline:** Use `.github/pull_request_template.md`, keep governance PRs cohesive, and record exact validation statuses (`Passed` / `Failed` / `Not executed` / `Not applicable`).
- **CodeRabbit coordination:** `.coderabbit.yaml` runs automatically for Build check, Code quality, and Best practices. Focus AI reviews on cross-service contracts, security, performance, database, architecture, and behavioral regressions.
- **Temporary files:** Never stage `target/`, `*.log`, `.env`, `firebase-service-account.json`, scratch outputs, or unrelated IDE files.
