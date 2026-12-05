---
name: mukiflow-python-fastapi
description: Build FastAPI services - Pydantic models, dependency injection, async correctly, auth, errors, OpenAPI - production-ready.
---

1. Pydantic v2 models for request/response; never return ORM objects directly; explicit response_model and status codes.
2. Dependencies (Depends) for DB sessions, auth and settings; settings via pydantic-settings from environment/Key Vault.
3. Async only with async libraries (asyncpg, httpx.AsyncClient); no blocking calls in async endpoints (use threadpool otherwise).
4. Consistent error responses via exception handlers; validate auth tokens fully; CORS restricted to known origins.
5. Health endpoints, structured logging, OpenTelemetry instrumentation; run with uvicorn/gunicorn workers sized to the container.
