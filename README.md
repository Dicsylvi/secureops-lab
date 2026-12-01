
# SecureOps Lab

## Multi-Cloud DevOps, DevSecOps & Cloud Security Portfolio

A hands-on engineering portfolio demonstrating infrastructure automation,
secure cloud configuration, CI/CD workflows, vulnerability management,
and operational troubleshooting across AWS and Microsoft Azure.

The project emphasizes reproducible deployments, security controls,
cost awareness, and verifiable technical evidence.

## Project Objectives

- Provision and manage cloud infrastructure using Terraform.
- Apply Infrastructure as Code and Git version-control practices.
- Implement cloud networking and identity security controls.
- Build CI/CD workflows with automated security validation.
- Investigate vulnerabilities and document remediation decisions.
- Implement cloud monitoring and troubleshooting workflows.
- Compare AWS and Azure security and operational practices.

## Technology Stack

| Area | Technologies |
|------|--------------|
| Cloud Platforms | AWS, Microsoft Azure |
| Infrastructure as Code | Terraform |
| Version Control | Git, GitHub |
| CI/CD | GitHub Actions, Jenkins |
| Containers | Docker |
| Security Scanning | Trivy, TruffleHog, SonarCloud, Snyk, OWASP ZAP |
| Cloud Security | AWS IAM, CloudTrail, Azure RBAC |
| Observability | AWS CloudWatch, Azure Monitor |

Technologies listed above represent the planned project scope.
Not all integrations have been implemented.

## Project Roadmap

- [x] Initialize local Git repository
- [x] Configure Terraform file exclusions
- [x] Initialize and validate Terraform AWS provider
- [x] Verify AWS CLI authentication
- [x] Configure GitHub remote
- [ ] Publish initial GitHub repository
- [ ] Deploy and validate AWS networking infrastructure
- [ ] Implement IAM least-privilege controls
- [ ] Implement CI/CD automation
- [ ] Integrate automated security scanning
- [ ] Implement logging and monitoring
- [ ] Deploy Azure infrastructure
- [ ] Document cross-cloud security architecture

## Repository Structure

    secureops-lab/
    ├── README.md
    ├── .gitignore
    └── aws/
        └── 01-foundations/
            ├── providers.tf
            ├── main.tf
            ├── variables.tf
            ├── outputs.tf
            └── .terraform.lock.hcl

Additional directories will be introduced as labs are implemented.

## Security Practices

- Use temporary AWS credentials rather than embedding access keys.
- Exclude Terraform state and sensitive variable files from Git.
- Commit Terraform provider lock files for reproducibility.
- Review infrastructure plans before deployment.
- Apply least-privilege IAM permissions.
- Validate security controls using reproducible commands.
- Sanitize evidence before publishing.

## Cost Management

AWS development is performed in a dedicated lab environment
with a $20 monthly AWS budget and budget notifications.

AWS budgets are alerts, not hard spending limits.
Resources will be reviewed for cost and destroyed when no
longer required.

## Evidence and Documentation

Each completed lab will include:

1. Architecture and design rationale
2. Infrastructure configuration
3. Deployment and validation commands
4. Security verification results
5. Troubleshooting findings, where applicable
6. Cleanup and cost considerations

## Current Status

Phase 1: AWS Terraform foundations.

Terraform initialization and configuration validation are complete.
AWS authentication has been verified. Infrastructure provisioning
has not yet begun.
