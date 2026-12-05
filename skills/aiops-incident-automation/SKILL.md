---
name: mukiflow-aiops-incident-automation
description: AIOps - reduce alert noise, correlate signals, detect anomalies and automate safe diagnostic runbooks - with humans approving actions.
---

1. Reduce noise first: deduplicate and group related alerts (same service, same root symptom); remove alerts without action.
2. Correlate signals: deploys, config changes, dependency health and alerts on one timeline (KQL joins, deployment annotations).
3. Anomaly detection on key SLIs (e.g. KQL series_decompose_anomalies, Azure Monitor dynamic thresholds) to catch issues static thresholds miss.
4. Automate diagnostics, not risky fixes: scripts that gather logs, metrics and recent changes into the incident; mitigations need human approval.
5. Measure: MTTD, MTTR, alert volume per on-call shift; feed findings into postmortems.
