# SecureOps Lab

AWS-first cloud infrastructure, security and DevSecOps portfolio built with Terraform, AWS CLI and GitHub Actions. Azure work is planned, not implemented.

## Implemented scope

- VPC and four public/private subnets in `us-east-2`, two Availability Zones, Internet Gateway and isolated private routing (no NAT).
- Restricted application-to-database security-group policy (TCP 5432), isolated security group, and AWS API validation.
- GitHub Actions Terraform checks, Trivy misconfiguration scanning and read-only live security-group validation through GitHub OIDC.
- VPC Flow Logs delivered to CloudWatch Logs with seven-day retention. **An explicit packet-level REJECT record was not confirmed.**
- Encrypted, versioned S3 remote state with native `.tflock` locking, successful migration and zero-drift plan.
- Dedicated scoped Terraform state IAM role; positive and negative AWS API access tests passed. **Terraform was not executed under the restricted role.**

## Lab reports

Numbering below is the **documentation sequence** for the verified work; it should not be interpreted as evidence of separate historical exercises where the original record grouped multiple stages.

| Report | Topic | Status |
|---|---|---|
| 01 | [VPC Provisioning and AWS Authorization](docs/lab-01-vpc.md) | Documented |
| 02 | [Subnets and Routing](docs/lab-02-subnets-routing.md) | Documented |
| 03 | [Isolated Security Group](docs/lab-03-isolated-sg.md) | Documented |
| 04 | [Application and Database Security Groups](docs/lab-04-app-db-sg.md) | Documented |
| 05 | [Security Group Policy Validation](docs/lab-05-sg-policy-validation.md) | Documented |
| 06 | [Dynamic Security Group Identification](docs/lab-06-dynamic-sg-discovery.md) | Documented |
| 07 | [Trivy IaC Scanning in CI](docs/lab-07-trivy-ci.md) | Documented |
| 08 | [VPC Flow Logs Configuration](docs/lab-08-vpc-flow-logs.md) | Documented |
| 09 | [VPC Flow Logs Runtime Test](docs/lab-09-flow-logs-runtime-test.md) | Verified with limitations |
| 10 | [S3 Backend Security Controls](docs/lab-10-s3-backend-hardening.md) | Documented |
| 11 | [Terraform Remote State Migration](docs/lab-11-remote-state.md) | Documented |
| 12 | [GitHub OIDC and Live Security Validation](docs/lab-12-github-oidc.md) | Documented |
| 13 | [Terraform State IAM Least Privilege](docs/lab-13-state-access-iam.md) | Documented |

## Repository layout

- [`aws/01-foundations/`](aws/01-foundations/) — Terraform infrastructure and policy test code.
- [`aws/02-state-security/`](aws/02-state-security/) — IAM policy and trust documents for the state backend and GitHub OIDC.
- [`.github/workflows/`](.github/workflows/) — Terraform validation, Trivy and live security-group checks.
- [`docs/`](docs/) — evidence-based implementation reports.

## Security and cost notes

Do not commit AWS credentials, Terraform state, or local recovery backups. The live backend bucket name and account number are masked in these public-facing reports as `<ACCOUNT_ID>`. **Source Terraform configuration, IAM policy files and workflow configurations may still contain the real account ID for functional reasons; review the entire repository before claiming account-wide redaction.** An AWS account ID is an identifier, not a secret.

## Remaining work

Verify restricted-role end-to-end Terraform execution, test versioned-state recovery, consider state retention/lifecycle controls, and complete the Azure phase. Do not represent these as implemented.
