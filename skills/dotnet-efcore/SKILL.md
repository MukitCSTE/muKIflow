---
name: mukiflow-dotnet-efcore
description: Data access with Entity Framework Core - modeling, migrations, query performance, concurrency - safely in production.
---

1. Migrations via `dotnet ef migrations add`; review the generated SQL (`dotnet ef migrations script`); expand-contract for breaking schema changes.
2. Queries: AsNoTracking for reads, projections (Select) instead of loading graphs, explicit Include, no N+1, pagination everywhere.
3. Concurrency tokens (rowversion) on contended entities; transactions only where needed; DbContext scoped per request.
4. Indexes for new query patterns; check execution plans for heavy queries; avoid client evaluation.
5. Tests against a real database with Testcontainers (SQL Server/PostgreSQL), not the in-memory provider.
