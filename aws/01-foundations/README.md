# AWS VPC Provisioning and Deployment Validation

## Overview

Provisioned an AWS VPC using Terraform in `us-east-2`. The lab covers infrastructure provisioning, AWS Organizations SCP enforcement, AWS CLI validation, and Terraform state management.

The initial deployment was blocked by an SCP in `us-east-1`. After investigating the authorization failure, the provider Region was changed to `us-east-2`, where deployment succeeded.

## Infrastructure Configuration

| Component | Configuration |
|---|---|
| AWS Region | `us-east-2` (Ohio) |
| VPC | `secureops-lab-vpc` |
| VPC CIDR | `10.20.0.0/16` |
| DNS resolution | Enabled |
| DNS hostnames | Enabled |
| Provisioning | Terraform |
| AWS authentication | Temporary credentials using a named AWS CLI profile |

Resource tags:

- `Project: SecureOps-Lab`
- `Environment: Lab`
- `ManagedBy: Terraform`
- `Name: secureops-lab-vpc`

## Terraform Deployment

The VPC is defined in `main.tf`. Provider configuration, version constraints, and default resource tags are maintained in `providers.tf`.

### Deployment Commands

```bash
export AWS_PROFILE=secureops-lab

terraform init
terraform fmt
terraform validate
terraform plan
terraform apply
```

The execution plan proposed one VPC:

```text
Plan: 1 to add, 0 to change, 0 to destroy.
```

The VPC was subsequently created in `us-east-2`.

## AWS Authorization Troubleshooting

### Issue: SCP Denied VPC Creation

The initial deployment in `us-east-1` failed with:

```text
UnauthorizedOperation
ec2:CreateVpc
Explicit deny in a service control policy
```

An additional read operation, `ec2:DescribeVpcs`, was also denied in `us-east-1`.

### Investigation

1. Confirmed the active AWS identity using `aws sts get-caller-identity`.
2. Verified that the account belonged to an AWS Organization.
3. Identified an explicit SCP deny affecting EC2 API operations in `us-east-1`.
4. Tested `ec2:DescribeVpcs` in `us-east-2` and confirmed the operation was permitted.
5. Updated the Terraform AWS provider to `us-east-2`.
6. Revalidated the configuration and deployed the VPC.

The SCP was not modified or bypassed. The deployment was completed in a Region where the required operation was permitted.

### Issue: Expired AWS Login Session

During planning, Terraform returned:

```text
No valid credential sources found
login session has expired
```

Renewed the AWS CLI session using:

```bash
aws login --profile secureops-lab
```

Verified authentication using AWS STS before rerunning Terraform.

## Deployment Validation

Used AWS CLI to verify the deployed VPC:

```bash
aws ec2 describe-vpcs \
  --profile secureops-lab \
  --region us-east-2 \
  --vpc-ids <VPC_ID> \
  --query 'Vpcs[].{ID:VpcId,CIDR:CidrBlock,State:State,Tags:Tags}' \
  --output json
```

### Verification Results

| Check | Result |
|---|---|
| VPC state | `available` |
| CIDR | `10.20.0.0/16` |
| DNS settings | Enabled in Terraform configuration |
| Resource tags | Verified |
| Terraform state refresh | Successful |
| Terraform plan after deployment | No changes |

Post-deployment verification:

```text
No changes. Your infrastructure matches the configuration.
```

Terraform detected no configuration drift during the post-deployment plan.

## Security Controls and Operational Considerations

- Used temporary AWS credentials through the `secureops-lab` profile.
- Kept AWS credentials out of Terraform configuration files.
- Excluded Terraform state and sensitive variable files from Git using `.gitignore`.
- Committed `.terraform.lock.hcl` to retain provider version selections.
- Applied standard resource tags for identification and management.
- Reviewed Terraform execution plans before deployment.
- Retained the AWS project's existing spending controls.

The current Terraform state is stored locally. Remote state storage, encryption controls, and state locking have not yet been configured.

No EC2 instances, NAT gateways, or load balancers were provisioned.

## Current Scope and Next Steps

**Completed:** VPC provisioning, AWS CLI validation, SCP troubleshooting, and Terraform drift verification.

**Pending:**

- Public and private subnet configuration
- Route tables and route associations
- Internet gateway configuration
- Security group ingress and egress controls
- Network exposure validation
- CI/CD deployment validation
- Remote Terraform state management

The VPC will be retained for the next networking lab.

## VPC Subnet Design and Routing

Extended the VPC across two Availability Zones in `us-east-2` using Terraform-managed subnets, route tables, subnet associations, and an Internet Gateway.

### Subnet Allocation

| Subnet | Availability Zone | CIDR |
|---|---|---|
| Public A | us-east-2a | `10.20.1.0/24` |
| Public B | us-east-2b | `10.20.2.0/24` |
| Private A | us-east-2a | `10.20.11.0/24` |
| Private B | us-east-2b | `10.20.12.0/24` |

Automatic public IPv4 assignment is disabled on all four subnets.

### Route Table Configuration

Created separate public and private route tables with explicit subnet associations.

**Public route table**

- `10.20.0.0/16 → local`
- `0.0.0.0/0 → igw-00c1dccc26a66224a`

**Private route table**

- `10.20.0.0/16 → local`

The Internet Gateway is attached to the VPC. The private route table has no default internet route.

### Deployment Validation

Verified the configuration using AWS CLI:

- Confirmed all four subnets are available and assigned to the intended Availability Zones
- Verified subnet CIDR allocation and automatic public IPv4 assignment settings
- Confirmed explicit route table associations for public and private subnets
- Verified the Internet Gateway attachment is available
- Confirmed the public default route is active
- Confirmed the private route table contains only the local VPC route
- Ran `terraform plan` after deployment; no configuration drift was detected

### Security Considerations

The current configuration separates public and private subnet routing.

The public subnets have an internet gateway route, but no public-facing workloads have been deployed.

The private subnets have no direct internet default route. Internal VPC routing remains available, subject to security groups and network ACLs.

Security group policy, workload-level connectivity tests, and traffic filtering validation are not included in this stage.

### Next Steps

Implement security groups with explicit ingress and egress rules. Validate network exposure and access paths before deploying application workloads.

## Security Group Policy — Deny-All Baseline

Created a Terraform-managed security group named `secureops-isolated-sg` in the SecureOps Lab VPC.

### Policy Configuration

| Setting | Value |
|---|---|
| Security group | `secureops-isolated-sg` |
| VPC | `secureops-lab-vpc` |
| Ingress | No rules |
| Egress | No rules |
| Terraform resource | `aws_security_group.isolated` |

The security group explicitly defines empty ingress and egress rule sets rather than retaining AWS's default outbound allow-all rule.

### Validation

Queried the deployed security group using AWS CLI:

```bash
aws ec2 describe-security-groups \
  --profile secureops-lab \
  --region us-east-2 \
  --group-ids sg-0c3ae3139eeabd2c4 \
  --query 'SecurityGroups[].{GroupName:GroupName,Ingress:IpPermissions,Egress:IpPermissionsEgress}' \
  --output json
```

AWS returned:

```json
{
  "GroupName": "secureops-isolated-sg",
  "Ingress": [],
  "Egress": []
}
```

Ran `terraform plan` after deployment. Terraform reported no configuration drift.

### Security Considerations

The security group currently has no attached workloads.

AWS API verification confirms the configured rule set. Network traffic enforcement has not been tested.

Future work will introduce workload-specific security groups, restricted ingress and egress rules, and connectivity validation.

## Workload Security Group Policy

Configured application and database security groups using Terraform with dedicated ingress and egress rule resources.

### Access Policy

| Source | Destination | Protocol | Port |
|---|---|---|---|
| Application SG | Database SG | TCP | 5432 |

The application security group permits outbound PostgreSQL traffic to the database security group. The database security group permits inbound PostgreSQL traffic only from the application security group.

Security group references are used instead of CIDR-based rules to scope access to network interfaces associated with the specified security groups.

### Deployment Validation

Verified the deployed rules using `aws ec2 describe-security-group-rules`.

AWS returned exactly two rules:

- Application egress: TCP 5432, destination database SG
- Database ingress: TCP 5432, source application SG

No unrestricted ingress or egress rules were returned.

A post-deployment `terraform plan` reported no configuration drift.

### Limitations

The security groups are not attached to running workloads. Rule configuration has been verified through the AWS API, but network connectivity and traffic enforcement have not been tested.

## Automated Security Group Policy Validation

Implemented `tests/validate_sg_policy.py` to validate deployed AWS security group rules against an expected policy.

The script queries AWS using `describe-security-group-rules` and compares the returned permissions against the defined application, database, and isolated security group rules.

### Validation Coverage

- Application egress restricted to database TCP 5432
- Database ingress restricted to application TCP 5432
- Isolated security group has no rules
- Unexpected or missing security group rules detected

### Test Results

**Positive validation**

Executed the validator against the deployed AWS security groups.

Result: All four policy checks passed. Exit code `0`.

**Negative validation**

Created a temporary copy of the validator and changed the expected application egress port from TCP 5432 to TCP 3306.

The validator reported the missing TCP 3306 rule and unexpected TCP 5432 rule.

Result: Policy mismatch detected. Exit code `1`.

The negative test modified only the expected policy in a temporary script. No AWS security group rules were changed.

### Limitations

The validation script uses security group IDs from the current deployment. Future improvements will retrieve resource IDs dynamically.

Validation is currently executed manually. CI/CD integration and runtime network connectivity testing remain planned.

## Terraform Output-Based Security Group Validation

Updated the security group policy validator to retrieve resource identifiers dynamically from Terraform outputs instead of using hardcoded AWS security group IDs.

### Implementation

Added three Terraform outputs in `outputs.tf`:

- `app_security_group_id`
- `db_security_group_id`
- `isolated_security_group_id`

Refactored `tests/validate_sg_policy.py` to execute `terraform output -json` and retrieve the security group identifiers before querying AWS.

The validator uses these identifiers to compare deployed security group rules against the expected application-to-database policy.

### Validation Results

Executed the refactored validator against the deployed AWS environment.

All four policy checks passed with exit code `0`.

A subsequent `terraform plan` reported no infrastructure changes.

### Current Limitations

The validator requires access to the Terraform state, AWS CLI, and valid AWS credentials.

AWS region and CLI profile remain configured in the script. CI/CD execution and runtime connectivity testing have not yet been implemented.

## CI/CD Infrastructure Security Scanning

Integrated Trivy Terraform misconfiguration scanning into `.github/workflows/terraform-validate.yml`.

The GitHub Actions workflow runs two security checks:

- **Security report:** Scans for LOW, MEDIUM, HIGH, and CRITICAL misconfigurations without failing the workflow based on findings.
- **Security gate:** Returns a failure when HIGH or CRITICAL misconfigurations are detected.

The Trivy GitHub Action is pinned to a full commit SHA. The workflow does not require AWS credentials or modify deployed infrastructure.

### Validation Results

GitHub Actions workflow run #2 completed successfully for commit `3d99e32`.

The security report identified one MEDIUM finding:

- **AWS-0178:** VPC Flow Logs not enabled
- **Affected resource:** `aws_vpc.secureops`
- **File:** `aws/01-foundations/main.tf`
- **Status:** Open

The HIGH/CRITICAL enforcement step reported zero findings and passed.

### Remediation Plan

Evaluate VPC Flow Logs configuration, log destination, retention, and associated AWS costs before enabling the control.

The finding remains open and has not been suppressed.

### Validation Scope

Trivy scans Terraform source configuration. It does not validate live AWS resource configuration or runtime network connectivity.

Live security group policy validation remains available through `tests/validate_sg_policy.py` and is not yet part of GitHub Actions.

## VPC Flow Logs — Security Finding Remediation

Implemented VPC Flow Logs with CloudWatch Logs as the destination.

### Configuration

- Flow Log: `fl-00dbd0b765cced111`
- VPC: `secureops-lab-vpc`
- Traffic type: `ALL`
- CloudWatch log group: `/secureops-lab/vpc/flow-logs`
- Retention: 7 days
- Delivery IAM role restricted using `aws:SourceAccount` and `aws:SourceArn`
- Log-writing permissions scoped to the destination log group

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

## VPC Flow Logs — Runtime Validation

Deployed a temporary Amazon Linux 2023 EC2 instance in the private subnet to investigate VPC Flow Logs delivery and security group enforcement.

### Test Configuration

- Instance type: `t3a.micro`
- Subnet: `secureops-private-a`
- Private IP: `10.20.11.39`
- Public IPv4: None
- Security group: `secureops-isolated-sg`
- Root storage: 8 GiB encrypted gp3, configured for deletion on termination

The instance was configured to attempt outbound UDP traffic to `10.20.12.250:9999`.

### Validation Results

- AWS reported the VPC Flow Log as `ACTIVE` with delivery status `SUCCESS`.
- CloudWatch created log stream `eni-00c2ee4c7631c6bc0-all`.
- A `NODATA` record was delivered, confirming delivery of Flow Logs status data.
- No matching `REJECT` record was found.
- EC2 console output showed cloud-init entering its final stage and subsequently receiving SIGTERM during shutdown.

**Outcome:** Flow Log delivery was verified. Packet-level traffic reporting and security group rejection were not demonstrated.

### Resource Cleanup

The temporary EC2 instance `i-0dc509bd0779bb047` was terminated through Terraform.

AWS confirmed that root EBS volume `vol-0c3b818462a82a6db` no longer exists.

A subsequent `terraform plan` reported no infrastructure drift.

### Follow-up

A future connectivity test should capture explicit startup-script execution evidence and allow sufficient time for CloudWatch Flow Log aggregation and delivery before shutting down the test workload.

## Terraform Remote State Security

### S3 Backend Configuration

Migrated Terraform state from the local backend to Amazon S3 in `us-east-2`.

The backend uses:

- **Bucket:** `secureops-lab-tfstate-330986845167`
- **State key:** `aws/01-foundations/terraform.tfstate`
- **Encryption:** SSE-S3 (`AES256`)
- **Bucket versioning:** Enabled
- **Public access:** All four S3 Block Public Access settings enabled
- **Transport security:** Bucket policy denies insecure HTTP requests from non-AWS-service principals
- **State locking:** Native S3 locking configured using `use_lockfile = true`

The S3 bucket was created through the AWS Console. Its security configuration and bucket policy were verified through the AWS CLI.

### Access and Locking Validation

Validated S3 `PutObject`, `GetObject`, and `DeleteObject` operations using temporary test objects.

SHA-256 comparison confirmed that the downloaded validation object matched the uploaded file.

Verified S3 conditional object creation using `If-None-Match: *`. A second conditional upload to the same key returned `PreconditionFailed`, demonstrating conflict prevention.

Temporary validation object versions were permanently deleted.

### State Migration

Created a local recovery backup before migration and verified its SHA-256 hash against the original state file.

Executed `terraform init -migrate-state` and confirmed successful S3 backend initialization.

Post-migration verification confirmed:

- Remote state object exists in S3 with SSE-S3 encryption and versioning
- Terraform retrieved all 25 original state addresses, comprising 22 managed resources and 3 data sources
- A live `terraform plan` reported no infrastructure changes
- No active `.tflock` object remained after the plan

### IAM Authorization Investigation

The active role had the AWS-managed `AdministratorAccess` policy, no permissions boundary, and no inline policies.

IAM policy simulation reported explicit denies for S3 administrative operations. However, actual S3 bucket creation and configuration succeeded.

The precise cause of the simulation discrepancy was not established.

### Remaining Security Improvements

- Establish and validate a dedicated least-privilege IAM identity or role for Terraform state access
- Verify recovery procedures using S3 object versions
- Review retention and lifecycle management for historical state and lockfile versions
- Verify concurrent Terraform operations are prevented by native state locking
- Evaluate whether the S3 bucket's security configuration should be managed through a separate Terraform root module

## Automated AWS Security Group Validation with GitHub OIDC

Implemented GitHub Actions authentication to AWS using OpenID Connect (OIDC) and a dedicated IAM role, `secureops-github-ci-sg-validator`.

### IAM Security Controls

- Registered GitHub Actions as an AWS IAM OIDC identity provider.
- Restricted role assumption to the SecureOps Lab repository's verified immutable identity and the `main` branch.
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

### Remaining Improvements

- Implement and test a separate least-privilege Terraform state-access role.
- Validate explicit authorization denials for the CI role.
- Add automated negative tests to the CI pipeline.
- Assess protection of the `main` branch and deployment workflow governance.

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
