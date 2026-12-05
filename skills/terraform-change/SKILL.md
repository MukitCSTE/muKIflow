---
name: mukiflow-terraform-change
description: Change Terraform safely - format, validate, plan only, and report the blast radius. Never apply.
---

1. Never run `terraform apply` or `destroy`; never touch state files. A human applies through the pipeline.
2. Follow the module and variable conventions already in the repo. Pin provider and module versions as the repo does. Check current provider docs with Context7 before using an argument you are unsure of.
3. After editing: `terraform fmt -recursive`, `terraform validate`, and `tflint` if present.
4. Run `terraform plan` against dev only, if credentials allow read-only planning. Summarize: resources to add / change / destroy, and anything replaced (forces replacement).
5. Flag in the handoff: deletes, replacements, IAM or network changes, anything touching prod. If `checkov` or `infracost` exist, run them and include the result.
