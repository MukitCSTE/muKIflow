---
name: mukiflow-supply-chain-security
description: Keep dependencies, build and images trustworthy - pinning, lockfiles, vulnerability scans, SBOM, provenance.
---

1. Lockfiles committed and used in CI (npm ci, dotnet restore --locked-mode, pip install with hashes, go.sum).
2. Scan: the repo's audit tool plus `trivy fs .`; fix high/critical with the smallest safe upgrade; note accepted risks.
3. New dependency? Check maintenance, license and popularity; prefer the standard library or an existing dependency.
4. Pin GitHub Actions and base images by version or digest; least-privilege CI tokens; no secrets on pull_request from forks.
5. Generate an SBOM (syft or trivy) if the repo ships artifacts; keep it with the release.
