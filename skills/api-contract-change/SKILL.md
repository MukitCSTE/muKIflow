---
name: mukiflow-api-contract-change
description: Change an API (REST, gRPC, GraphQL, events) without breaking its consumers - spec first, additive, versioned.
---

1. Update the contract first (OpenAPI, proto, GraphQL schema, event schema), then the code to match it.
2. Additive by default: new optional fields, new endpoints. Renames and removals go through deprecation: keep the old one, mark it deprecated, add the new one.
3. If a breaking change is unavoidable, version it (v2 endpoint or field) and note the consumer migration in the docs.
4. Update or add contract tests and generated clients the repo keeps in git.
5. Run `oasdiff breaking` (OpenAPI) or the repo's schema check if available and include the result.
