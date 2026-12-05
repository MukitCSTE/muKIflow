---
name: mukiflow-dotnet-aspnetcore-api
description: Build ASP.NET Core Web APIs the professional way - minimal APIs or controllers, validation, ProblemDetails, versioning, auth, health checks.
---

1. Follow the repo's style (minimal APIs or controllers); thin endpoints, logic in services; async with CancellationToken end to end.
2. Validate requests (FluentValidation or DataAnnotations); return RFC 7807 ProblemDetails; never leak exception details.
3. AuthN/Z with Microsoft.Identity.Web/JWT bearer, policy-based authorization on every endpoint; deny by default.
4. OpenAPI document updated with the code; API versioning for breaking changes; health checks (/health/live, /health/ready).
5. Resilience for outbound calls with Microsoft.Extensions.Http.Resilience (timeouts, retries); structured logging via ILogger with scopes.
