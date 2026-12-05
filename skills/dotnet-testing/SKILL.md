---
name: mukiflow-dotnet-testing
description: Test .NET code - xUnit/NUnit, FluentAssertions, NSubstitute/Moq, WebApplicationFactory, Testcontainers, coverage.
---

1. Unit tests per behavior with the repo's framework; Arrange-Act-Assert; one reason to fail; [Theory]/TestCase for variations.
2. Mock interfaces at boundaries only (NSubstitute/Moq); inject TimeProvider instead of DateTime.Now.
3. API tests with WebApplicationFactory and a test auth handler; assert status codes, ProblemDetails and contracts.
4. Integration with Testcontainers for databases and brokers; each test isolated (transactions or fresh schema).
5. Run `dotnet test --collect:"XPlat Code Coverage"` if the repo tracks coverage; keep tests fast and parallel-safe.
