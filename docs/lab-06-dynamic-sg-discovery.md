# Lab 06 — Dynamic Security Group Identification

> **Documentation scope:** This report records the **intermediate Terraform-output implementation**. The final validator subsequently switched to AWS API-based discovery for the OIDC job.

## Terraform Output-Based Security Group Validation

Updated the security group policy validator to retrieve resource identifiers dynamically from Terraform outputs instead of using hardcoded AWS security group IDs.

### Implementation

Added three Terraform outputs in `outputs.tf`:

\- `app_security_group_id`

\- `db_security_group_id`

\- `isolated_security_group_id`

Refactored `tests/validate_sg_policy.py` to execute `terraform output -json` and retrieve the security group identifiers before querying AWS.

The validator uses these identifiers to compare deployed security group rules against the expected application-to-database policy.

### Validation Results

Executed the refactored validator against the deployed AWS environment.

All four policy checks passed with exit code `0`.

A subsequent `terraform plan` reported no infrastructure changes.

### Current Limitations

At this intermediate stage, the validator required Terraform state access. A later version discovers security groups directly through AWS APIs and no longer requires Terraform state access.

At this intermediate stage, CI/CD execution was not yet implemented. GitHub OIDC-based live validation was added later; runtime connectivity remains unverified.
