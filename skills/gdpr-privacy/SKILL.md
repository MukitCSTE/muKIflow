---
name: mukiflow-gdpr-privacy
description: Handle personal data under GDPR / DSGVO - minimization, purpose, retention, deletion, logging, data location.
---

1. Identify personal data the change touches (names, emails, IPs, IDs, location, health, payment).
2. Collect only what the feature needs; document the purpose; set a retention period and implement deletion/anonymization.
3. Never put personal data in logs, analytics, URLs, test fixtures or tickets; use synthetic data.
4. Keep data in the approved region; new processors or third-party calls need a human/DPO decision - flag them.
5. Support data subject rights where relevant (export, delete) and note the change for the records of processing.
