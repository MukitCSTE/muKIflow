---
name: mukiflow-docker-hardening
description: Make a Dockerfile smaller and safer - pinned base, multi-stage, non-root, no secrets - and verify it still builds.
---

1. Pin the base image to a specific version (and digest if the repo does). Prefer slim or distroless images the team already uses.
2. Multi-stage build: build tools only in the build stage; copy just the artifacts into the runtime stage.
3. Run as a non-root USER; no `curl | sh`; no secrets in ARG/ENV or layers (use build secrets).
4. Order layers for caching (dependency manifests before source). Add a .dockerignore if missing. Add HEALTHCHECK if the platform uses it.
5. Run `hadolint`, build the image locally, and `trivy image` if available. Report image size before/after and remaining findings.
