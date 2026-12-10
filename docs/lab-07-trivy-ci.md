# Lab 07 — Trivy IaC Scanning in CI

> **Documentation scope:** Historical implementation and verification evidence from the original AWS foundations README.

## CI/CD Infrastructure Security Scanning

Integrated Trivy Terraform misconfiguration scanning into `.github/workflows/terraform-validate.yml`.

The GitHub Actions workflow runs two security checks:

\- **Security report:** Scans for LOW, MEDIUM, HIGH, and CRITICAL misconfigurations without failing the workflow based on findings.

\- **Security gate:** Returns a failure when HIGH or CRITICAL misconfigurations are detected.

The Trivy GitHub Action is pinned to a full commit SHA. The workflow does not require AWS credentials or modify deployed infrastructure.

### Validation Results

GitHub Actions workflow run #2 completed successfully for commit `3d99e32`.

The security report identified one MEDIUM finding:

\- **AWS-0178:** VPC Flow Logs not enabled

\- **Affected resource:** `aws_vpc.secureops`

\- **File:** `aws/01-foundations/main.tf`

\- **Status at initial scan:** Open (subsequently remediated through VPC Flow Logs)

The HIGH/CRITICAL enforcement step reported zero findings and passed.

### Remediation Plan

Evaluate VPC Flow Logs configuration, log destination, retention, and associated AWS costs before enabling the control.

At the time of this scan, the finding remained open and was not suppressed. It was subsequently remediated by implementing VPC Flow Logs.

### Validation Scope

Trivy scans Terraform source configuration. It does not validate live AWS resource configuration or runtime network connectivity.

At this point, live security group policy validation was not yet part of GitHub Actions. It was subsequently integrated with AWS OIDC authentication.
