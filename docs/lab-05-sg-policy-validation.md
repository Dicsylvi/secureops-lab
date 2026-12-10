# Lab 05 — Security Group Policy Validation

> **Documentation scope:** Historical implementation and verification evidence from the original AWS foundations README.

## Automated Security Group Policy Validation

Implemented `tests/validate_sg_policy.py` to validate deployed AWS security group rules against an expected policy.

The script queries AWS using `describe-security-group-rules` and compares the returned permissions against the defined application, database, and isolated security group rules.

### Validation Coverage

\- Application egress restricted to database TCP 5432

\- Database ingress restricted to application TCP 5432

\- Isolated security group has no rules

\- Unexpected or missing security group rules detected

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

The validation script uses security group IDs from the current deployment. This was subsequently improved: the validator first used Terraform outputs and later discovered security groups directly through AWS APIs.

This describes the initial validator. GitHub Actions live validation was subsequently implemented; network connectivity testing remains unverified.
