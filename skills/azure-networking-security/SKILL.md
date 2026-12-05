---
name: mukiflow-azure-networking-security
description: Secure Azure networking - VNets, private endpoints, NSGs, Application Gateway/Front Door WAF, Defender for Cloud findings.
---

1. Data services (SQL, Storage, Key Vault, Cosmos, Service Bus) use private endpoints and disable public network access.
2. NSGs deny by default; allow only required ports and sources; no 0.0.0.0/0 to management ports.
3. Public apps sit behind Application Gateway or Front Door with WAF in prevention mode and TLS 1.2+.
4. Hub-spoke / private DNS zones per the platform team's landing zone; do not create parallel networks.
5. Check Defender for Cloud / Azure Policy findings for touched resources; fix or document accepted risk.
