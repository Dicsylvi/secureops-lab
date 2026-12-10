# Lab 01 — VPC Provisioning and AWS Authorization

> **Documentation scope:** The pending-work items below describe the **initial milestone**, not current project status.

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

\- `Project: SecureOps-Lab`

\- `Environment: Lab`

\- `ManagedBy: Terraform`

\- `Name: secureops-lab-vpc`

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

1\. Confirmed the active AWS identity using `aws sts get-caller-identity`.

2\. Verified that the account belonged to an AWS Organization.

3\. Identified an explicit SCP deny affecting EC2 API operations in `us-east-1`.

4\. Tested `ec2:DescribeVpcs` in `us-east-2` and confirmed the operation was permitted.

5\. Updated the Terraform AWS provider to `us-east-2`.

6\. Revalidated the configuration and deployed the VPC.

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

aws ec2 describe-vpcs \\

  --profile secureops-lab \\

  --region us-east-2 \\

  --vpc-ids <VPC_ID> \\

  --query 'Vpcs[].{ID:VpcId,CIDR:CidrBlock,State:State,Tags:Tags}' \\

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

\- Used temporary AWS credentials through the `secureops-lab` profile.

\- Kept AWS credentials out of Terraform configuration files.

\- Excluded Terraform state and sensitive variable files from Git using `.gitignore`.

\- Committed `.terraform.lock.hcl` to retain provider version selections.

\- Applied standard resource tags for identification and management.

\- Reviewed Terraform execution plans before deployment.

\- Retained the AWS project's existing spending controls.

At this initial VPC checkpoint, Terraform state was stored locally. It was subsequently migrated to an encrypted, versioned S3 backend with native locking (see Lab 11).

No EC2 instances, NAT gateways, or load balancers were provisioned.

## Current Scope and Next Steps

**Completed:** VPC provisioning, AWS CLI validation, SCP troubleshooting, and Terraform drift verification.

**Pending at this initial checkpoint (subsequently addressed in later lab reports):**

\- Public and private subnet configuration

\- Route tables and route associations

\- Internet gateway configuration

\- Security group ingress and egress controls

\- Network exposure validation

\- CI/CD deployment validation

\- Remote Terraform state management

The VPC will be retained for the next networking lab.

## Configuration Portability Hardening

Updated the AWS provider to use `var.aws_region` rather than a
hardcoded Region. The variable defaults to `us-east-2`.

Terraform validation passed, and a subsequent plan reported
no infrastructure changes.
