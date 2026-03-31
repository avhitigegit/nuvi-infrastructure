# NUVI Infrastructure — Terraform

## Project Overview

NUVI is an online renting platform. This repository contains all AWS infrastructure defined as Terraform code.

## Stack

| Layer | Service |
|---|---|
| Compute | EC2 (Amazon Linux 2023, Spring Boot on port 8080) |
| Database | RDS MySQL 8.0 (private subnet) |
| Cache | ElastiCache Redis 7.0 (private subnet, TLS + AUTH) |
| Storage | S3 (versioned, SSE-S3, private) |
| Email | SES v2 (transactional email) |
| SMS / OTP | SNS SMS (direct publish, Transactional type) |
| IAM | Dedicated app user with least-privilege policy |
| Observability | CloudWatch Logs |
| Region | ap-south-1 (Mumbai) |

## Directory Layout

```
nuvi-infrastructure/
  modules/          # Reusable Terraform modules (vpc, ec2, rds, s3, elasticache, ses, sns, iam, cloudwatch)
  environments/
    dev/            # Development environment
    staging/        # Staging environment
    prod/           # Production environment
```

## How to Use

All Terraform commands are run from inside an environment directory, not the repo root.

```bash
# Development
cd environments/dev
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with real values (never commit this file)
terraform init
terraform plan
terraform apply

# Staging / Prod — same pattern
cd environments/staging   # or prod
```

## Before First Run

1. Create the S3 state bucket and DynamoDB lock table (once, manually or via bootstrap).
2. In each environment's `backend.tf`, replace `REPLACE_WITH_ACCOUNT_ID` with your actual AWS account ID.
3. In each environment's `terraform.tfvars`, replace all placeholder values.
4. Create an EC2 key pair in the AWS console and set `key_name` accordingly.
5. Look up the current Amazon Linux 2023 AMI ID for `ap-south-1` and set `ami_id`.

## Important Rules

- **Never hardcode secrets.** All sensitive values (DB password, Redis auth token, etc.) come from `terraform.tfvars` which is gitignored.
- **Least-privilege IAM.** The app IAM user has only S3, SES, and SNS permissions scoped to NUVI resources.
- **State is remote.** Each environment writes state to its own S3 key with DynamoDB locking.
- **SSH access** — the EC2 security group allows port 22 from `0.0.0.0/0` as a placeholder. Restrict this to your office/home IP in production (`modules/vpc/main.tf`).
- **SES** — after `terraform apply`, verify the sender email address by clicking the link sent to the inbox.
- **SSM Parameter Store** — store runtime secrets (DB URL, Redis URL, IAM credentials) in SSM and load them in the EC2 user-data or application startup, not in environment files.
- **`.terraform.lock.hcl` is committed** to pin provider versions. `*.tfvars` is gitignored.
