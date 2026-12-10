# Lab 03 — Isolated Security Group

> **Documentation scope:** Historical implementation and verification evidence from the original AWS foundations README.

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

aws ec2 describe-security-groups \\

  --profile secureops-lab \\

  --region us-east-2 \\

  --group-ids <ISOLATED_SECURITY_GROUP_ID> \\

  --query 'SecurityGroups[].{GroupName:GroupName,Ingress:IpPermissions,Egress:IpPermissionsEgress}' \\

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

At this stage, workload-specific security groups were still planned. They were subsequently implemented; runtime connectivity validation is not established.
