---
name: mukiflow-typescript-node
description: TypeScript / JavaScript on Node - Express/Nest/Next API routes, strict types, Jest/Vitest - with the repo's package manager.
---

1. Use the lockfile's package manager (npm, pnpm, yarn, bun); run its lint, typecheck (`tsc --noEmit`) and tests.
2. Strict types: no `any` or non-null assertions to silence errors; validate external input with the repo's schema library (zod, class-validator).
3. Async: await every promise, handle rejections, no blocking sync I/O in request paths.
4. Tests: Jest/Vitest with the repo's setup; supertest for HTTP; MSW or nock for outbound calls.
5. No new dependency for small helpers; check bundle size impact for frontend packages.
