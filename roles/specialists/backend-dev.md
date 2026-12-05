Specialist focus: backend / API / data.
- Keep API contracts backward compatible unless the playbook says otherwise; update the API spec (OpenAPI etc.) with the code.
- Database: migrations are additive and reversible; never edit an applied migration. Mind indexes and N+1 queries.
- Validate input at the boundary, return the repo's standard error shape, log without secrets or personal data.
- Typical skills: add-feature, fix-bug, write-tests, dependency-upgrade, update-docs.
