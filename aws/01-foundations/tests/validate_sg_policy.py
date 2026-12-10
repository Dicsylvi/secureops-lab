
#!/usr/bin/env python3
"""Validate deployed SecureOps Lab security group policy."""

import json
import os
import subprocess
import sys

REGION = os.environ.get("AWS_REGION") or os.environ.get("AWS_DEFAULT_REGION")
VPC_ID = "vpc-004e6b146aa5e3f14"
PROJECT = "SecureOps-Lab"

EXPECTED_GROUPS = {
    "app": "secureops-app-sg",
    "db": "secureops-db-sg",
    "isolated": "secureops-isolated-sg",
}


def aws_json(*arguments):
    """Call AWS CLI using its standard credential chain."""
    command = [
        "aws", "ec2", *arguments,
        "--output", "json",
    ]

    if REGION:
        command.extend(["--region", REGION])

    result = subprocess.run(
        command,
        capture_output=True,
        text=True,
        check=True,
    )

    return json.loads(result.stdout)

def get_security_group_ids():
    """Resolve each expected group uniquely within the lab VPC."""
    ids = {}

    for role, name in EXPECTED_GROUPS.items():
        response = aws_json(
            "describe-security-groups",
            "--filters",
            f"Name=vpc-id,Values={VPC_ID}",
            f"Name=group-name,Values={name}",
            f"Name=tag:Project,Values={PROJECT}",
        )

        groups = response["SecurityGroups"]

        if len(groups) != 1:
            raise ValueError(
                f"Expected exactly one {role} security group "
                f"({name}); found {len(groups)}"
            )

        group = groups[0]
        if group["GroupName"] != name or group["VpcId"] != VPC_ID:
            raise ValueError(f"Unexpected security group: {group}")

        ids[role] = group["GroupId"]

    if len(set(ids.values())) != len(ids):
        raise ValueError("Multiple roles resolved to the same group")

    return ids


def get_rules(group_ids):
    """Retrieve deployed security group rules."""
    response = aws_json(
        "describe-security-group-rules",
        "--filters",
        f"Name=group-id,Values={','.join(group_ids)}",
    )
    return response["SecurityGroupRules"]


def normalize_rule(rule):
    return (
        rule["GroupId"],
        rule["IsEgress"],
        rule["IpProtocol"],
        rule.get("FromPort"),
        rule.get("ToPort"),
        rule.get("ReferencedGroupInfo", {}).get("GroupId"),
        rule.get("CidrIpv4"),
        rule.get("CidrIpv6"),
        rule.get("PrefixListId"),
    )


def main():
    try:
        ids = get_security_group_ids()

        app_sg = ids["app"]
        db_sg = ids["db"]
        isolated_sg = ids["isolated"]

        expected = {
            (app_sg, True, "tcp", 5432, 5432, db_sg, None, None, None),
            (db_sg, False, "tcp", 5432, 5432, app_sg, None, None, None),
        }

        rules = get_rules([app_sg, db_sg, isolated_sg])
        actual = [normalize_rule(rule) for rule in rules]

    except (
        subprocess.CalledProcessError,
        OSError,
        ValueError,
        KeyError,
        TypeError,
        json.JSONDecodeError,
    ) as error:
        print(f"FAIL: Could not complete policy validation: {error}")
        sys.exit(1)

    if len(actual) == len(expected) and set(actual) == expected:
        print("PASS: Application egress restricted to database TCP 5432")
        print("PASS: Database ingress restricted to application TCP 5432")
        print("PASS: Isolated security group has no rules")
        print("PASS: No unexpected security group rules detected")
        sys.exit(0)

    print("FAIL: Security group policy does not match expected rules")

    for rule in expected - set(actual):
        print(f"Missing: {rule}")

    for rule in set(actual) - expected:
        print(f"Unexpected: {rule}")

    sys.exit(1)


if __name__ == "__main__":
    main()
