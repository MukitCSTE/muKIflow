---
name: mukiflow-threat-modeling
description: Quick STRIDE threat model for a new feature, endpoint or infrastructure change before building it.
---

1. Draw the flow in text: actors, entry points, data stores, trust boundaries, data sensitivity (personal data, secrets, money).
2. For each boundary walk STRIDE: Spoofing, Tampering, Repudiation, Information disclosure, Denial of service, Elevation of privilege.
3. For each real threat: likelihood, impact, and the control (authn/z, validation, encryption, rate limit, logging).
4. Turn controls into acceptance criteria and tests in the playbook.
5. Keep it to one page in the artifacts folder; link it from the PR.
