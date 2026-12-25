---
name: database-review
description: >-
  Reviews JPA entities, repositories, GenericSpecification filters, PostgreSQL schemas, indexing,
  transactions, and migration readiness across odc-server's 8 DB-backed services. Use when editing
  entities, queries, repositories, or database configuration.
---

# Database Review

## Purpose
Protect PostgreSQL data integrity, schema evolution safety, and query efficiency across `odc-server`'s 8 service databases (`user_db`, `company_db`, `checklist_db`, `project_db`, `notification_db`, `payment_db`, `operation_db`, `file_db`).

## Activation Conditions
- Creating or altering JPA `@Entity` classes, relationships, or `@Column` constraints.
- Writing custom JPQL/native queries, `GenericSpecification` filters, or pagination queries.
- Evaluating indexing, `ddl-auto`, connection pooling, or Flyway/Liquibase adoption (`TD-004`).

## Negative Activation Conditions
- Do NOT activate for stateless services (`api-gateway`, `eureka-server`, `config-server`, `email-service`) or documentation-only changes.

## Required Context
- `.agents/rules/performance.md` and `docs/ai/architecture/CODING_CONVENTIONS_AND_INVARIANTS.md`
- Target `@Entity`, `@Repository`, service `@Transactional` boundaries, and service `application.yml`

## Execution Procedure
1. **Conventions & invariants:** Verify `BaseEntity` usage (`UUID id`, `isDeleted`, auditing fields), `BigDecimal` for money (`payment-service`), proper enum mapping (`@Enumerated(EnumType.STRING)` vs. ordinal risk).
2. **Schema safety:** Remember all 8 DB services currently default to `ddl-auto: ${JPA_DDL_AUTO:update}` with no migration tool (`TD-004`). Flag renames, type changes, or `NOT NULL` additions without default/backfill plans as breaking.
3. **Query & indexing review:** Check for N+1 lazy-loading traps, `FetchType.EAGER`, missing `Pageable`, repository calls inside loops, soft-delete predicate omissions, and missing indexes on FKs/lookup/outbox columns.
4. **Transaction discipline:** Verify `@Transactional` scope avoids long network calls (gRPC/HTTP/PayOS/S3); check concurrency/locking on wallet/balance updates and outbox polling.
5. **Isolation & config:** Confirm no cross-service table access and flag hardcoded DB host defaults (e.g., `payment-service` `DB_HOST` tracked in `TD-004`).

## Expected Output
- Schema/query/transaction findings per `docs/ai/context/FINDING_SCHEMA.md` (distinguishing `Confirmed` vs. `Hypothesis`).
- Migration/backfill/rollback note whenever entity schemas change.

## Validation Checklist
- [ ] Backward compatibility with existing PostgreSQL data assessed.
- [ ] Monetary and outbox invariants checked where relevant.
- [ ] No destructive DDL proposed without explicit approval and backup plan.

## Stop Conditions
- Stop before executing schema drops, destructive migrations, or changing production `ddl-auto` without explicit approval.

## Related Skills
- `performance-analysis`, `architecture-review`, `security-audit`
