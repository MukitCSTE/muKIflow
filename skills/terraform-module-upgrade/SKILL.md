---
name: mukiflow-terraform-module-upgrade
description: Upgrade a Terraform provider or module version safely with changelog review and a plan-only diff. Never apply.
---

1. Read the provider/module changelog between current and target version (Context7 or the Terraform registry via the Terraform plugin). List breaking changes and deprecated arguments used in this repo.
2. Change the version constraint the way the repo pins versions. Update `.terraform.lock.hcl` with `terraform init -upgrade` only if credentials allow a read-only init; otherwise note it for the human.
3. Fix deprecated or renamed arguments. Add `moved` blocks instead of letting resources be destroyed and recreated.
4. `terraform fmt`, `validate`, `tflint`; `terraform plan` against dev only. Any "must be replaced" or destroy is a blocker to report, not to accept.
5. Handoff: versions from → to, breaking changes handled, plan summary (add/change/destroy), anything deferred.
