# Lab 11 — Terraform Remote State Migration

> **Documentation scope:** State migration and validation. The bucket-hardening portion is in Lab 10.

## Terraform Remote State Migration

### State Migration

Created a local recovery backup before migration and verified its SHA-256 hash against the original state file.

Executed `terraform init -migrate-state` and confirmed successful S3 backend initialization.

Post-migration verification confirmed:

\- Remote state object exists in S3 with SSE-S3 encryption and versioning

\- Terraform retrieved all 25 original state addresses, comprising 22 managed resources and 3 data sources

\- A live `terraform plan` reported no infrastructure changes

\- No active `.tflock` object remained after the plan

### IAM Authorization Investigation

The active role had the AWS-managed `AdministratorAccess` policy, no permissions boundary, and no inline policies.

IAM policy simulation reported explicit denies for S3 administrative operations. However, actual S3 bucket creation and configuration succeeded.

The precise cause of the simulation discrepancy was not established.

### Backend Portability Hardening

Removed the machine-specific `profile` setting from `backend.tf`.
Authentication now uses the standard AWS credential chain.

Reinitialized the existing S3 backend with `terraform init -reconfigure`
using `AWS_PROFILE=secureops-lab`. A subsequent Terraform plan reported
no infrastructure changes.

The bucket, state key, Region, encryption, locking, and account
restrictions were preserved.

### Remaining Security Improvements

\- Dedicated least-privilege IAM state-access role: **subsequently implemented and API-tested** (see Lab 13)

\- Verify recovery procedures using S3 object versions

\- Review retention and lifecycle management for historical state and lockfile versions

\- Verify concurrent Terraform operations are prevented by native state locking

\- Evaluate whether the S3 bucket's security configuration should be managed through a separate Terraform root module
