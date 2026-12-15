# Lab 14 — Container Supply Chain Security

## Objective

Implement a verifiable container supply-chain security pipeline using Docker,
Trivy, Syft, GitHub Actions, GitHub OIDC, Amazon ECR, and Sigstore Cosign.

## Architecture

GitHub Actions builds a container image and enforces a Trivy vulnerability
gate. Syft generates a CycloneDX SBOM. The validated Docker image is exported
and transferred to a separate publishing job using GitHub Actions artifacts.

The publishing job verifies the archive checksum, obtains temporary AWS
credentials through GitHub OIDC, and publishes the approved image to a private
Amazon ECR repository. Cosign signs the published image by its immutable
registry digest and verifies the signature against the GitHub workflow identity.

## Implementation

- Base image: Alpine Linux 3.22.
- Container runs as non-root user `secureops` (UID 100).
- Trivy blocks images with detected HIGH or CRITICAL vulnerabilities.
- Syft generates a CycloneDX JSON SBOM as a GitHub Actions artifact.
- The Docker image is transferred between CI jobs without rebuilding.
- The publishing job verifies the transferred archive's SHA-256 checksum.
- GitHub OIDC provides temporary AWS credentials without stored access keys.
- A dedicated IAM role restricts publishing to the SecureOps ECR repository.
- ECR uses immutable tags and AES-256 encryption.
- Cosign performs keyless signing and verifies the published image by digest.

## Vulnerability Remediation Evidence

The initial `secureops-lab:1.0` image contained seven HIGH package-level
findings involving three distinct CVEs.

The Dockerfile was updated to upgrade Alpine packages during the image build.

A subsequent Trivy scan of `secureops-lab:1.1` reported zero HIGH and zero
CRITICAL findings. The enforced Trivy gate returned exit code 0.

This demonstrates remediation of the detected findings, not an assertion
that the image is free from all vulnerabilities.

## SBOM Evidence

Syft v1.57.2 successfully generated a CycloneDX 1.7 JSON SBOM locally.

The local image catalog reported 16 software packages. The resulting
CycloneDX document contained 98 components, which are not equivalent
to 98 installed software packages.

GitHub Actions subsequently generated and uploaded a CycloneDX SBOM
as a workflow artifact.

## AWS Security Controls

The private ECR repository is located in `us-east-2`.

Repository controls:

- Immutable image tags.
- AES-256 encryption at rest.
- Lifecycle policy configured to expire images exceeding a count of five.

The dedicated GitHub OIDC role, `secureops-github-ecr-publisher`,
restricts AWS authentication to the repository's immutable identity and
the `ecr-publish` environment. GitHub environment deployment restrictions
permit only `main`.

The role has repository-scoped ECR image publishing and retrieval permissions,
plus `ecr:GetAuthorizationToken`.

Policy configuration:

- `aws/03-container-security/iam/ecr-publisher-trust.json`
- `aws/03-container-security/iam/ecr-publisher-policy.json`

## Signing and Verification Evidence

GitHub Actions successfully published and signed an image associated
with commit `3687809ecd75a7ee84a96fe6c988d656b8793e17`.

Verified registry digest:

`sha256:26db16deb2848f7e8ce577757c0709d91c9a08d5d85f7c5d549382887bbf14ab`

Cosign v3 successfully signed the image using keyless signing.

Independent verification from macOS confirmed:

- Valid Cosign signature claims.
- Offline verification of transparency-log evidence.
- Signing certificate validation against trusted certificate authorities.
- Successful verification using the expected GitHub workflow identity
  and GitHub Actions OIDC issuer.

## Protected Publishing Environment — December 15, 2026

Updated the `publish-ecr` job to use the `ecr-publish` environment.
Publishing is restricted to pushes on `main`.

The publisher IAM trust policy now requires:

- Audience: `sts.amazonaws.com`.
- Immutable repository identity: `Dicsylvi@54989478/secureops-lab@1479497800`.
- Subject: `repo:Dicsylvi@54989478/secureops-lab@1479497800:environment:ecr-publish`.

IAM Access Analyzer returned zero errors, one warning, and one suggestion.
No wildcard subjects are configured.

The updated IAM trust policy was verified using `aws iam get-role`.

The December 15, 2026 GitHub Actions run passed:

- Container build and security scanning.
- AWS authentication through GitHub OIDC.
- Amazon ECR publishing.
- Cosign keyless image signing.
- Cosign signature verification.

Published image tag:

`f2f1619f1a0701e710efb4c84bd9435828bc96e2`

Verified image digest:

`sha256:0984daec7ee7d5e749615d3d4dfb016861a9ebbd0306213153af554743cdccbf`

Cosign verified the signature claims, transparency-log evidence,
and signing certificate.

Deployment-time admission enforcement remains planned.

## Limitations and Follow-up

- Vulnerability enforcement currently targets HIGH and CRITICAL findings.
- The pipeline demonstrates container supply-chain controls, not a deployed
  application or Kubernetes runtime.
- The image archive checksum provides transfer-integrity evidence, not
  independent provenance.
- ECR lifecycle behavior for OCI signature artifacts requires further
  verification before relying on the retention policy to preserve signatures.
- ECR and IAM resources were provisioned using AWS CLI and are not currently
  managed by Terraform.
- Signature verification is performed by the CI workflow and independently
  from macOS; deployment-time admission enforcement is not implemented.
