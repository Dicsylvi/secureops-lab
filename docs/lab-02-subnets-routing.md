# Lab 02 — Subnets and Routing

> **Documentation scope:** Historical implementation and verification evidence from the original AWS foundations README.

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

\- `10.20.0.0/16 → local`

\- `0.0.0.0/0 → <INTERNET_GATEWAY_ID>`

**Private route table**

\- `10.20.0.0/16 → local`

The Internet Gateway is attached to the VPC. The private route table has no default internet route.

### Deployment Validation

Verified the configuration using AWS CLI:

\- Confirmed all four subnets are available and assigned to the intended Availability Zones

\- Verified subnet CIDR allocation and automatic public IPv4 assignment settings

\- Confirmed explicit route table associations for public and private subnets

\- Verified the Internet Gateway attachment is available

\- Confirmed the public default route is active

\- Confirmed the private route table contains only the local VPC route

\- Ran `terraform plan` after deployment; no configuration drift was detected

### Security Considerations

The current configuration separates public and private subnet routing.

The public subnets have an internet gateway route, but no public-facing workloads have been deployed.

The private subnets have no direct internet default route. Internal VPC routing remains available, subject to security groups and network ACLs.

Security group policy and runtime traffic-filtering validation were outside this networking-stage scope. Security group policy was added in later labs; the subsequent runtime REJECT test remained inconclusive.

### Next Steps

Historical next step: implement scoped security groups. This was completed and separately validated in later reports; workload-level connectivity remains unverified.

## Availability Zone Configuration Hardening

Replaced the four hardcoded subnet Availability Zone assignments
with `var.availability_zones[0]` and `var.availability_zones[1]`.

The defaults preserve the existing `us-east-2a` and `us-east-2b`
placements. Terraform validation passed, and the plan reported
no subnet replacements or infrastructure changes.

The defaults remain Region-specific; automatic AZ discovery
has not been implemented.
