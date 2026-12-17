# SecureOps Lab

[![Terraform Validation](https://github.com/Dicsylvi/secureops-lab/actions/workflows/terraform-validate.yml/badge.svg?branch=main)](https://github.com/Dicsylvi/secureops-lab/actions/workflows/terraform-validate.yml)

AWS-first cloud infrastructure and DevSecOps portfolio using Terraform, AWS, GitHub Actions and security validation. Azure integration is planned.

## Architecture

```mermaid
flowchart TB
    subgraph AWS["AWS — us-east-2"]
        VPC["Terraform-managed VPC"]
        PUB["Public subnets — 2 AZs"]
        PRIV["Private subnets — 2 AZs; no NAT"]
        APP["Application security group"]
        DB["Database security group"]
        ISO["Isolated security group"]
        FLOW["VPC Flow Logs"]
        CW["CloudWatch Logs — 7-day retention"]
        VPC --> PUB
        VPC --> PRIV
        VPC --> APP
        VPC --> DB
        VPC --> ISO
        APP -->|"TCP 5432 only"| DB
        VPC --> FLOW --> CW
    end
    subgraph CI["GitHub Actions"]
        STATIC["Terraform validation + Trivy IaC scan"]
        OIDC["GitHub OIDC federation"]
        ROLE["Read-only AWS security group validator role"]
        OIDC --> ROLE
    end
    ROLE -.->|"DescribeSecurityGroups / DescribeSecurityGroupRules"| APP
    ROLE -.-> DB
    ROLE -.-> ISO
```

*The security groups are policy controls, not running application/database workloads. A temporary EC2 instance was used for a Flow Logs test and removed.*

## Implemented and verified

- Terraform-managed VPC, four subnets across two Availability Zones, public routing and isolated private routing.
- Application-to-database security-group rules restricted to TCP 5432, plus a no-ingress/no-egress security group; live AWS API policy checks.
- GitHub Actions Terraform checks, Trivy IaC scanning with a HIGH/CRITICAL gate, and OIDC-authenticated live security-group validation.
- VPC Flow Logs delivered to CloudWatch with seven-day retention; delivery was confirmed, **but an explicit packet-level `REJECT` record was not demonstrated**.
- Encrypted, versioned S3 remote Terraform state with native lockfile support; migration and no-change plan verified.
- Scoped Terraform state IAM role with AWS API access/denial tests, lockfile validation, successful Terraform backend initialization, remote-state reads, and a no-change plan.
- Region/AZ variables, provider-derived Flow Logs ARN Region, standard credential-chain backend authentication, and SHA-pinned GitHub Actions.
- Container supply-chain pipeline with Docker, Trivy HIGH/CRITICAL vulnerability enforcement, Syft CycloneDX SBOMs, GitHub OIDC authentication, private ECR publishing, and Cosign keyless signing and signature verification.

## Lab reports

| Lab | Report | Status | Skills demonstrated |
|---|---|---|---|
| 01 | [VPC and AWS authorization](docs/lab-01-vpc.md) | ✅ Verified | Terraform provisioning, SCP troubleshooting, drift detection |
| 02 | [Subnets and routing](docs/lab-02-subnets-routing.md) | ✅ Verified | Network segmentation, route-table design, AZ configuration |
| 03 | [Isolated security group](docs/lab-03-isolated-sg.md) | ✅ Verified | Default-deny network controls, AWS API validation |
| 04 | [Application/database security groups](docs/lab-04-app-db-sg.md) | ✅ Verified | Least-privilege network access, SG-to-SG rules |
| 05 | [Security group policy checks](docs/lab-05-sg-policy-validation.md) | ✅ Verified | Automated security validation, positive/negative tests |
| 06 | [Dynamic security group identification](docs/lab-06-dynamic-sg-discovery.md) | ✅ Verified (superseded by Lab 12) | Terraform outputs, validation script refactoring |
| 07 | [Trivy IaC scanning](docs/lab-07-trivy-ci.md) | ✅ Verified | CI/CD security scanning, policy-as-code quality gate |
| 08 | [VPC Flow Logs](docs/lab-08-vpc-flow-logs.md) | ✅ Verified | CloudWatch observability, IAM trust conditions, cost-aware retention |
| 09 | [Flow Logs runtime test](docs/lab-09-flow-logs-runtime-test.md) | ⚠️ Verified with limitations | Runtime troubleshooting, evidence assessment, resource cleanup |
| 10 | [S3 backend hardening](docs/lab-10-s3-backend-hardening.md) | ✅ Verified | S3 encryption, public-access controls, versioning, conditional writes |
| 11 | [Remote state migration](docs/lab-11-remote-state.md) | ✅ Verified | State migration, backup integrity, locking, backend portability |
| 12 | [GitHub OIDC validation](docs/lab-12-github-oidc.md) | ✅ Verified | OIDC federation, short-lived credentials, CI/CD supply-chain controls |
| 13 | [State access IAM](docs/lab-13-state-access-iam.md) | ⚠️ Verified with limitations | IAM least privilege, STS role assumption, access-denial testing |
| 14 | [Container supply-chain security](docs/lab-14-container-supply-chain.md) | ✅ Verified | Trivy image scanning, Syft SBOM, GitHub OIDC, ECR, Cosign signing and verification |
| 15 | [Kubernetes admission and image security](docs/lab-15-kubernetes-security.md) | ⚠️ Verified with limitations | Kyverno, non-root enforcement, restricted ECR access, Cosign signature validation |

**CI evidence:** GitHub Actions Terraform Validation [run #11](https://github.com/Dicsylvi/secureops-lab/actions/runs/48657175670) passed both AWS Foundations and Live AWS Security Groups checks for commit `1344761`.

## Repository structure

- [`aws/01-foundations/`](aws/01-foundations/) — Terraform configuration, outputs and security policy validation.
- [`aws/02-state-security/`](aws/02-state-security/) — S3 backend and IAM policy documents.
- [`.github/workflows/`](.github/workflows/) — Terraform validation, Trivy scans and read-only AWS validation.
- [`docs/`](docs/) — implementation details, test evidence and limitations.

Reports mask the account ID as `<ACCOUNT_ID>`; Terraform and IAM source files keep the real value, which AWS treats as an identifier, not a secret.

## Next phase

🔜 **Azure integration** — not started. Other follow-up work includes restricted-role end-to-end Terraform validation, versioned-state recovery and state lifecycle review.
