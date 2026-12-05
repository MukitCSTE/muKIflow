---
name: mukiflow-dotnet
description: .NET / C# work - ASP.NET Core, EF Core, xUnit/NUnit - following the repo's conventions and modern idioms.
---

1. Build and test with `dotnet build` and `dotnet test` (the solution file the repo uses); respect nullable reference types and analyzers as errors.
2. ASP.NET Core: dependency injection, async all the way (no .Result/.Wait()), CancellationToken passed through, ProblemDetails for errors, validation at the edge.
3. EF Core: migrations via `dotnet ef migrations add`, reviewed SQL, no lazy-loading surprises, AsNoTracking for reads.
4. Tests: xUnit/NUnit with FluentAssertions if present; WebApplicationFactory for API tests; Testcontainers for databases.
5. Config via IOptions; secrets from user-secrets locally and Key Vault in Azure.
