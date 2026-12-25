# SecureOps Lab

[![Terraform Validation](https://github.com/Dicsylvi/secureops-lab/actions/workflows/terraform-validate.yml/badge.svg?branch=main)](https://github.com/Dicsylvi/secureops-lab/actions/workflows/terraform-validate.yml)

AWS-first cloud infrastructure and DevSecOps portfolio using Terraform, AWS, GitHub Actions and security validation. Azure integration is planned.

## Architecture

```mermaid
flowchart TB
    subgraph GHA["GitHub Actions"]
        IAC["Terraform validation and Trivy IaC scan"]
        LIVE["OIDC: read-only security group validation"]
        BUILD["Container build, Trivy gate and Syft SBOM"]
        PUBLISH["OIDC: ECR publish and Cosign keyless signing"]
        BUILD --> PUBLISH
    end

    subgraph AWS["AWS — us-east-2"]
        VPC["Terraform-managed VPC"]
        SUBNETS["Public and isolated private subnets — 2 AZs"]
        SG["Application, database and isolated security groups"]
        LOGS["VPC Flow Logs to CloudWatch — 7-day retention"]
        STATE["Versioned, encrypted S3 Terraform state and lockfile"]
        STATE_ROLE["Scoped Terraform state-access IAM role"]
        ECR["Private ECR — immutable tags, signed image"]
        VPC --> SUBNETS
        VPC --> SG
        VPC --> LOGS
        STATE_ROLE --> STATE
    end

    subgraph LOCAL["Local kind Kubernetes cluster — not EKS"]
        NS["secureops-test: PSA restricted v1.37"]
        ALLOW["Kyverno ECR-only image allowlist"]
        VERIFY["Kyverno Cosign signer and digest verification"]
        RBAC["Namespaced Secret-specific RBAC"]
        NS --> ALLOW --> VERIFY
        RBAC -.-> VERIFY
    end

    IAC -.-> VPC
    LIVE -.-> SG
    PUBLISH --> ECR
    ECR -.->|"Verified by digest with temporary read-only registry credentials"| VERIFY
```

*Architecture shows implemented components, not a continuous deployment path to Kubernetes. The app/database security groups are network controls, not running workloads. The kind cluster is local; ECR verification required a temporary Secret, which was removed after testing. An EC2 instance used for a Flow Logs test was removed.*

## Implemented and verified

- Terraform-managed AWS VPC, public and isolated private subnets across two Availability Zones, security-group segmentation, and live AWS security-group validation.
- VPC Flow Logs delivered to CloudWatch with seven-day retention. An explicit packet-level `REJECT` record was not demonstrated.
- Encrypted and versioned S3 remote state with lockfiles; scoped state IAM access, state migration, access-denial checks and no-change plan verification.
- GitHub Actions Terraform validation, Trivy IaC scanning, OIDC-based read-only AWS validation, and SHA-pinned actions.
- Container pipeline with Trivy HIGH/CRITICAL enforcement, Syft CycloneDX SBOM, private immutable-tag ECR publishing via GitHub OIDC, and Cosign keyless signing/verification.
- Local Terraform-managed kind cluster with Kyverno policies denying privileged and root Pod configurations; namespace-scoped ECR-only image allowlist and signer verification.
- Kubernetes admission tests: signed digest accepted; unsigned digest, untrusted signer, tag reference, Docker Hub image and similarly named ECR repository denied.
- Kubernetes Pod Security Admission `restricted:v1.37`: privileged Pod denied in `secureops-test`; privileged `kubectl debug` ephemeral-container update denied in an isolated PSA test namespace.
- IAM and Kubernetes RBAC: repository-scoped ECR reader permission tests, Secret-specific access tests, and removal of temporary ECR publishing credentials/resources after negative testing.

**Scope and limitations:**

- Lab 15 policies apply to `secureops-test`. The Kyverno registry allowlist was tested on Pod creation, not the separate `pods/ephemeralcontainers` subresource.
- Pod Security Admission denied a privileged ephemeral container in an isolated test namespace. PSA does not enforce image registry restrictions.
- Private ECR signature checks require temporary registry credentials. The test Secret was removed after validation.
- The pinned kind node image applies to new clusters; `ignore_changes` prevents replacement of the current cluster. GitHub Actions did not previously run Lab 15 admission tests. The new offline policy suite is pending CI verification.

- Lab 15 CI: GitHub Actions Terraform Validation workflow #27 passed on commit `aa81dd3` (`main`). Both Lab 15 Terraform validation jobs and the Kyverno offline policy test job passed. The local Kyverno suite passed 15/15 assertions. Trivy configuration scanning completed in reporting mode (`exit-code: 0`); findings have not yet been reviewed.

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
| 15 | [Kubernetes admission and image security](docs/lab-15-kubernetes-security.md) | ⚠️ Verified with limitations | Kyverno ECR allowlist, signed/unsigned image admission, digest enforcement, PSA, IAM/RBAC |

**Historical AWS Foundations CI evidence (not automated Lab 15 testing):** GitHub Actions Terraform Validation [run #11](https://github.com/Dicsylvi/secureops-lab/actions/runs/48657175670) passed both AWS Foundations and Live AWS Security Groups checks for commit `1344761`.

## Repository structure

- [`aws/01-foundations/`](aws/01-foundations/) — AWS VPC, routing, security groups, Flow Logs and Terraform policy validation.
- [`aws/02-state-security/`](aws/02-state-security/) — Terraform S3 state and IAM policy documents.
- [`aws/03-container-security/`](aws/03-container-security/) — Dockerfile and container supply-chain configuration.
- [`aws/04-kubernetes-security/`](aws/04-kubernetes-security/) — kind/IAM Terraform, Kyverno policies, PSA manifest, least-privilege RBAC, installation script and sanitized evidence.
- [`.github/workflows/`](.github/workflows/) — Terraform/Trivy checks, read-only AWS validation and container build/publish security jobs.
- [`docs/`](docs/) — lab reports, validation evidence and known limitations.

Documentation masks AWS account IDs where appropriate. Source configurations contain non-secret AWS resource identifiers required for their operation.

## Next phase

🔜 **Azure integration** — not started. Other follow-up work includes restricted-role end-to-end Terraform validation, versioned-state recovery and state lifecycle review.
