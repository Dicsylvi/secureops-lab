# Lab 08 — VPC Flow Logs Configuration

> **Documentation scope:** Historical implementation and verification evidence from the original AWS foundations README.

## VPC Flow Logs — Security Finding Remediation

Implemented VPC Flow Logs with CloudWatch Logs as the destination.

### Configuration

\- Flow Log: `fl-00dbd0b765cced111`

\- VPC: `secureops-lab-vpc`

\- Traffic type: `ALL`

\- CloudWatch log group: `/secureops-lab/vpc/flow-logs`

\- Retention: 7 days

\- Delivery IAM role restricted using `aws:SourceAccount` and `aws:SourceArn`

\- Log-writing permissions scoped to the destination log group

### Deployment Validation

AWS CLI confirmed the Flow Log status as `ACTIVE` and delivery status as `SUCCESS`.

CloudWatch Logs reported seven-day retention.

A post-deployment `terraform plan` reported no configuration drift.

No network traffic records have been independently verified.

### Security Scan Results

**AWS-0178 — Missing VPC Flow Logs**

Status: Remediated.

Trivy no longer reported AWS-0178 following the Terraform implementation.

**AWS-0017 — Customer-managed KMS encryption not configured**

Severity: LOW.

Status: Open — risk accepted temporarily.

CloudWatch Logs encrypts stored log data by default. A customer-managed KMS key has not been configured because of additional cost and key-management requirements.

This decision will be reviewed if the lab's logging or compliance requirements change.

### Cost Controls

Seven-day log retention limits stored log history. Log delivery and ingestion remain usage-based and are not capped by the retention setting.

## IAM Trust Policy Portability Hardening

Updated the Flow Logs IAM trust-policy `aws:SourceArn` condition
to derive its Region from `data.aws_region.current.region`.

The `aws:SourceAccount` restriction and VPC Flow Logs resource
scope were preserved.

Corrected an AWS provider deprecation warning by replacing
`data.aws_region.current.name` with `.region`.

Terraform validation passed without warnings, and the plan
reported no infrastructure changes.
