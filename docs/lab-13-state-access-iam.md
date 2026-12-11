# Lab 13 — Terraform State IAM Least Privilege

## Scope

Implemented a dedicated `secureops-terraform-state-role` trusted to be assumed by the existing AWS role at path `/managed/AccountFullAccessRole`. Attached inline `SecureOpsTerraformStateAccess` policy restricted to the specified Terraform state key and its `.tflock` key. This is **not** the GitHub OIDC role.

## Policy restrictions

- `s3:ListBucket` limited by `s3:prefix` to the designated state and lockfile keys.
- State object: `s3:GetObject`, `s3:PutObject`; no `s3:DeleteObject` grant.
- Lockfile object: `s3:GetObject`, `s3:PutObject`, `s3:DeleteObject`.
- No EC2 permissions in the attached policy.

## Runtime verification

| Test | Observed result |
|---|---|
| Create state-access role and retrieve deployed inline policy | Successful |
| `sts:AssumeRole` from existing operator role | Successful |
| `sts:GetCallerIdentity` using `secureops-state-test` profile | Confirmed assumed state-access role |
| `s3api head-object` on actual Terraform state key | Allowed; 45,032 bytes; AES256; versioned |
| `s3api head-object` on an independently created unrelated S3 object | HTTP 403 Forbidden |
| `ec2:DescribeSecurityGroups` | `UnauthorizedOperation` (no identity-based allow) |
| Conditional `s3api put-object --if-none-match '*'` on lockfile key | Succeeded; generated test object version |
| `s3api delete-object` on lockfile key | Succeeded; generated delete marker |
| Inspect and remove the two test lockfile versions with admin profile | Succeeded; older versions and markers preserved |

## Limitations and safeguards

- Tests validated individual IAM and S3 API operations; **Terraform itself has not been run using this restricted role**.
- State object deletion was **not** tested by sending a destructive delete request. Its deletion restriction is supported by the reviewed IAM policy, not a live negative delete attempt.
- Do not run Terraform while a test lockfile exists. The test lockfile was removed, with the historical latest entry a delete marker.
- Backend authentication was subsequently made portable by removing the hardcoded AWS CLI profile. The existing S3 state location and security settings were preserved.
- Future verification: recovery from versioned state and S3 lifecycle rules..

## Terraform Backend Integration Validation

The existing S3 backend was configured to assume the dedicated
`secureops-terraform-state-role` for remote state access.

The AWS provider continued using the existing `secureops-lab`
credentials for infrastructure inspection.

Validation performed:

- `terraform fmt backend.tf` — passed.
- `terraform validate` — passed.
- `terraform init -reconfigure` — successfully initialized the S3 backend.
- `terraform state list` — retrieved 25 existing state addresses.
- `terraform plan -detailed-exitcode` — reported no infrastructure changes.
- S3 lockfile check — no current `.tflock` object remained after planning.

The backend role has restricted S3 state and lockfile permissions.
It does not have EC2 permissions.

The validation demonstrated state access and planning using
separate backend and provider identities. No Terraform apply
was performed using the restricted state-access role.
