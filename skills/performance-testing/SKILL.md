---
name: mukiflow-performance-testing
description: Measure and protect performance - benchmarks for hot code, load tests (k6, Gatling, JMeter) for endpoints - against staging only.
---

1. State the target first: p95 latency, throughput, memory, or query count, with the current baseline.
2. Micro: use the language's benchmark tool (BenchmarkDotNet, JMH, pytest-benchmark, Go bench) for hot paths.
3. Load: k6/Gatling scripts against a staging URL from config, ramping gently; never production or third-party hosts.
4. Profile before optimizing; fix the top cause (N+1 queries, missing index, sync I/O, allocations).
5. Report before/after numbers with the exact command; add a regression check if cheap.
