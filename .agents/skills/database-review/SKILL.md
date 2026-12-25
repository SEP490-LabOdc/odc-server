---
name: database-review
description: >-
  Reviews JPA entities, repositories, GenericSpecification filters, PostgreSQL schemas, query
  plans (EXPLAIN/EXPLAIN ANALYZE), indexing, transactions, and migration readiness across
  odc-server's 8 DB-backed services. Read-only governance review.
---

# Database Review

## Purpose
Protect PostgreSQL data integrity, schema evolution safety, and query efficiency across `odc-server`'s 8 service databases (`user_db`, `company_db`, `checklist_db`, `project_db`, `notification_db`, `payment_db`, `operation_db`, `file_db`).

## Activation Conditions
- Reviewing proposed or changed JPA `@Entity` classes, relationships, or `@Column` constraints.
- Reviewing custom JPQL/native queries, `GenericSpecification` filters, pagination queries, or `EXPLAIN` / `EXPLAIN ANALYZE` outputs.
- Evaluating indexing, `ddl-auto`, connection pooling, or Flyway/Liquibase readiness (`TD-004`).

## Negative Activation Conditions
- Do NOT activate for stateless services (`api-gateway`, `eureka-server`, `config-server`, `email-service`) or documentation-only edits.
- Do NOT execute DDL, migrations, schema drops, or data mutations against production databases.

## Required Context
- `.agents/rules/performance.md` and `docs/ai/architecture/CODING_CONVENTIONS_AND_INVARIANTS.md`
- Target `@Entity`, `@Repository`, service `@Transactional` boundaries, `application.yml`, and query plans if supplied (read-only)

## Execution Procedure
1. **Conventions & invariants:** Verify `BaseEntity` usage (`UUID id`, `isDeleted`, auditing fields), `BigDecimal` for money (`payment-service`), proper enum mapping (`@Enumerated(EnumType.STRING)` vs. ordinal risk).
2. **Schema safety:** Remember all 8 DB services default to `ddl-auto: ${JPA_DDL_AUTO:update}` with no migration tool (`TD-004`). Flag renames, type changes, or `NOT NULL` additions without default/backfill plans as breaking.
3. **Query & indexing review:** Check for N+1 lazy-loading traps, `FetchType.EAGER`, missing `Pageable`, repository calls inside loops, soft-delete predicate omissions, and missing indexes on FKs/lookup/outbox columns. Inspect `EXPLAIN` / `EXPLAIN ANALYZE` outputs (non-prod only) when available to confirm sequential scans, sort spills, or index misses.
4. **Transaction & pool discipline:** Verify `@Transactional` scope avoids long network calls (gRPC/HTTP/PayOS/S3); check concurrency/locking on wallet/balance updates, outbox polling, and HikariCP pool sizing risks.
5. **Isolation & config:** Confirm no cross-service table access and flag hardcoded DB host defaults (`TD-004`).

## Expected Output
- Schema/query/transaction findings per `docs/ai/context/FINDING_SCHEMA.md` (distinguishing `Confirmed` vs. `Hypothesis`), query-plan evidence notes, migration/backfill/rollback recommendations for human engineers, and follow-up issue candidates.

## Validation Checklist
- [ ] Backward compatibility with existing PostgreSQL data assessed.
- [ ] Monetary and outbox invariants checked where relevant.
- [ ] Zero schema/migration files modified and zero production DB mutations proposed unapproved.

## Stop Conditions
- Stop before running `EXPLAIN ANALYZE` on mutating statements (`INSERT`/`UPDATE`/`DELETE`) or against unauthorized/production databases.

## Related Skills
- `performance-analysis`, `performance-testing`, `architecture-review`, `security-audit`
