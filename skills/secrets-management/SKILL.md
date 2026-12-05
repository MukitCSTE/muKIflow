---
name: mukiflow-secrets-management
description: Handle secrets safely - vaults, environment injection, rotation - and remove any that leaked into code or history.
---

1. Secrets come from a vault (Azure Key Vault, AWS Secrets Manager, HashiCorp Vault) or CI secret store at runtime; never from code, config files in git or images.
2. Local development uses a gitignored .env with fake values and a committed .env.example.
3. Found a secret in code or history: stop and tell the human - it must be rotated first; then remove it from code (history rewrite is a human decision).
4. Prefer workload identity / managed identity / OIDC over long-lived keys.
5. Run gitleaks on the branch before finishing.
