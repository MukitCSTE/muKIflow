---
name: mukiflow-update-docs
description: Keep documentation in step with a code change - README, docs folder, API docs, config references, changelog and runbooks.
---

1. List what the change affects for a reader: new or changed commands, config keys, environment variables, API endpoints or fields, UI behavior, deploy steps.
2. Find where each is documented (`README*`, `docs/`, OpenAPI/Swagger files, `CHANGELOG*`, runbooks, code comments on public functions). Update those places; do not create new doc files unless the repo has none for this area.
3. Changelog: if the repo keeps one, add one line under the unreleased section in its existing format.
4. Architecture decisions (new service, new dependency, changed data flow): add a short ADR only if the repo already uses ADRs.
5. Keep the repo's tone and format. Docs describe the current state, not the history of your change.
6. In the handoff, list each doc file updated, or state "no user-facing change, no docs needed" with one reason.
