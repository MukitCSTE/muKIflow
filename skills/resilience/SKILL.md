---
name: mukiflow-resilience
description: Make calls to databases, APIs and queues robust - timeouts, retries with backoff, idempotency, circuit breakers.
---

1. Every outbound call has a timeout; no infinite waits.
2. Retry only idempotent operations, with exponential backoff and jitter, and a cap; use the platform library (Polly, resilience4j, tenacity).
3. Make handlers idempotent (idempotency keys, upserts) so retries and redeliveries are safe.
4. Fail fast with circuit breakers and fallbacks for non-critical dependencies; degrade gracefully.
5. Test the failure paths: timeouts, 5xx, duplicates.
