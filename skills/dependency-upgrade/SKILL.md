---
name: mukiflow-dependency-upgrade
description: Upgrade a library, framework or provider version with changelog review and full verification.
---

1. Read the changelog / migration guide between the current and target version (Context7 or the project's release notes). List breaking changes that affect this repo.
2. Upgrade one dependency (or one tightly coupled group) per change. Update the lockfile with the repo's package manager.
3. Fix breaking usages; do not silence deprecations without a note.
4. Run build, full tests and lint. Note any new warnings.
5. Handoff: versions from → to, breaking changes handled, anything deferred.
