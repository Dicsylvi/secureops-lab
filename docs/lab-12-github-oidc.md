# Lab 12 — GitHub OIDC and Live Security Validation

## Automated AWS Security Group Validation with GitHub OIDC

Implemented GitHub Actions authentication to AWS using OpenID Connect (OIDC) and a dedicated IAM role, `secureops-github-ci-sg-validator`.

### IAM Security Controls

- Registered GitHub Actions as an AWS IAM OIDC identity provider.

- Restricted role assumption to the repository's immutable GitHub identity and the `aws-validate` environment.
- Configured GitHub environment deployment restrictions to permit only the `main` branch.

- Restricted the OIDC token audience to `sts.amazonaws.com`.

- Granted the CI role only `ec2:DescribeSecurityGroups` and `ec2:DescribeSecurityGroupRules`.

- Kept the CI role separate from the existing infrastructure administration role.

- No long-lived AWS access keys are required by the live-validation job.

### Automated Validation

Refactored `validate_sg_policy.py` to discover deployed security groups directly through AWS APIs using their VPC, names, and project tags.

The validator checks:

- Application egress is restricted to database TCP port 5432.

- Database ingress is restricted to the application security group on TCP port 5432.

- The isolated security group contains no rules.

- No unexpected security-group rules are present.

The script returns a nonzero exit code when the deployed policy differs from the expected configuration.

### Validation Evidence

- Local live AWS security-group validation passed.

- A mocked unexpected SSH ingress rule was correctly rejected.

- GitHub Actions successfully completed both the AWS Foundations validation job and the live security-group validation job.

- The live-validation job is configured for pushes to `main`, while pull requests retain credential-free static checks.

### GitHub Actions Supply-Chain Hardening

Pinned all six GitHub Actions references to full 40-character commit
SHAs, including checkout, Terraform setup, Trivy, and AWS credentials.

Local validation confirmed all six references use SHA pinning.
GitHub Actions Terraform Validation run **#11** passed both jobs on commit `1344761` after the SHA-pinning changes (AWS Foundations: 33s; live security groups: 11s).

### Protected Environment Hardening — December 15, 2026

Updated the `live-security-validation` job to use the `aws-validate`
environment. GitHub environment restrictions permit only `main`.

The validator IAM trust policy now requires:

- Audience: `sts.amazonaws.com`.
- Immutable repository identity: `Dicsylvi@54989478/secureops-lab@1479497800`.
- Subject: `repo:Dicsylvi@54989478/secureops-lab@1479497800:environment:aws-validate`.

IAM Access Analyzer returned zero errors, one warning, and one suggestion.
No wildcard subjects are configured.

The updated IAM policy was deployed and verified using `aws iam get-role`.

GitHub Actions successfully authenticated through OIDC.

AWS STS confirmed:

`arn:aws:sts::330986845167:assumed-role/secureops-github-ci-sg-validator/SecureOpsGitHubCI`

The live security-group validation also passed.

### Remaining Improvements

- Separate least-privilege Terraform state-access role: **subsequently implemented and API-tested** (see Lab 13).

- Validate explicit authorization denials for the CI role.

- Add automated negative tests to the CI pipeline.

- Assess repository branch protection, required status checks, and administrator bypass controls. GitHub environment deployment restrictions for `main` have been verified.

### Troubleshooting and Remediation

**IAM policy parsing errors**

During IAM role creation and inline policy attachment, AWS returned `MalformedPolicyDocument` errors.

Inspection identified leading whitespace in both JSON policy files. Normalizing the documents and removing leading whitespace resolved the errors, allowing the role and inline policy to be created successfully.

**GitHub OIDC authentication failure**

The initial GitHub Actions live-validation job failed while attempting to assume the IAM role:

`Not authorized to perform sts:AssumeRoleWithWebIdentity`

The original IAM trust policy expected a names-based GitHub OIDC subject:

`repo:Dicsylvi/secureops-lab:ref:refs/heads/main`

A temporary GitHub Actions diagnostic step retrieved the token's non-sensitive identity claims. The actual subject used immutable owner and repository identifiers:

`repo:Dicsylvi@54989478/secureops-lab@1479497800:ref:refs/heads/main`

The trust policy was updated to match the observed subject while preserving the `main` branch and `sts.amazonaws.com` audience restrictions.

**Diagnostic workflow and YAML corrections**

The temporary OIDC diagnostic step encountered a Bash heredoc termination error after displaying the token claims. The diagnostic step was removed once the required information had been captured.

An earlier workflow review also identified a malformed action reference containing repeated `uses:` keywords. This was corrected before the initial CI execution.

**Resolution and verification**

After updating the IAM trust policy and removing the temporary diagnostic step, GitHub Actions completed both jobs successfully:

- Terraform Validation / Validate AWS Foundations

- Terraform Validation / Validate Live AWS Security Groups

The successful live-validation job confirmed that the GitHub workflow could authenticate through OIDC and complete the deployed security-group validation using its dedicated read-only IAM role.

No changes to the deployed VPC or security-group rules were required to resolve the authentication failure.
