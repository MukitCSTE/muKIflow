---
name: mukiflow-go
description: Go work - idiomatic packages, error handling, context, table-driven tests, go vet and staticcheck.
---

1. `go build ./...`, `go vet ./...`, `go test ./...` and the repo's linter (golangci-lint/staticcheck) must pass.
2. Errors: wrap with %w and context; no panics in library code; check every error.
3. Pass context.Context first; respect cancellation and timeouts; no goroutine leaks (who closes the channel?).
4. Table-driven tests with t.Run; httptest for handlers; race detector (`go test -race`) for concurrent code.
5. Small interfaces defined by the consumer; keep exported API minimal.
