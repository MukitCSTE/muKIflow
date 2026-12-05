---
name: mukiflow-data-pipeline
description: Build or change a data pipeline (ETL/ELT, dbt, Spark, Airflow, streaming) that is idempotent, tested and observable.
---

1. Idempotent by design: deterministic outputs, upserts or partition overwrite, safe to re-run and backfill.
2. Schema changes are compatible (add, don't break); update the data contract and downstream models.
3. Add data quality checks (not null, unique, accepted values, freshness, volume) and fail the run on violations.
4. Test transformations on small fixtures in CI; check query cost for large tables.
5. Monitor runs (duration, rows, failures) and document lineage and ownership.
