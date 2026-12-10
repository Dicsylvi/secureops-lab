# Lab 04 — Application and Database Security Groups

> **Documentation scope:** Historical implementation and verification evidence from the original AWS foundations README.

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

\- Application egress: TCP 5432, destination database SG

\- Database ingress: TCP 5432, source application SG

No unrestricted ingress or egress rules were returned.

A post-deployment `terraform plan` reported no configuration drift.

### Limitations

The security groups are not attached to running workloads. Rule configuration has been verified through the AWS API, but network connectivity and traffic enforcement have not been tested.
