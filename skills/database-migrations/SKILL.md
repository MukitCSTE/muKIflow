---
name: mukiflow-database-migrations
description: Change database schemas safely - reversible, backward-compatible migrations with zero-downtime patterns.
---

1. Use the repo's migration tool (EF Core, Flyway, Liquibase, Alembic, Prisma, golang-migrate); never edit an applied migration.
2. Expand-contract: add new columns/tables nullable first, backfill, switch code, then remove old ones in a later release.
3. Large tables: avoid locking operations; create indexes concurrently where supported; batch backfills.
4. Provide the down migration or a written rollback plan; test up and down on a fresh database.
5. Flag data loss, long locks or prod-only data issues as high risk for the human.
