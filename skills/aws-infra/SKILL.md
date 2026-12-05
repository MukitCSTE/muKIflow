---
name: mukiflow-aws-infra
description: AWS infrastructure via Terraform/CDK/CloudFormation - IAM, VPC, ECS/EKS, Lambda, S3 - plan only.
---

1. Change AWS only through the repo's IaC; aws CLI write commands are blocked for agents.
2. IAM least privilege: specific actions and resources, no wildcards on sensitive services; roles over users and keys.
3. S3: block public access, encryption, versioning where data matters; security groups closed by default.
4. Tags and naming per repo conventions; logs to CloudWatch with retention.
5. `terraform plan` / `cdk diff` only; report changes and cost impact for the human.
