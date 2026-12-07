
#!/usr/bin/env python3

"""Validate deployed SecureOps Lab security group policy."""

import json
import subprocess
import sys
from pathlib import Path

REGION = "us-east-2"
PROFILE = "secureops-lab"

TERRAFORM_DIR = Path(__file__).resolve().parents[1]


def get_security_group_ids():
    """Retrieve security group IDs from Terraform outputs."""

    result = subprocess.run(
        ["terraform", "output", "-json"],
        cwd=TERRAFORM_DIR,
        capture_output=True,
        text=True,
        check=True,
    )

    outputs = json.loads(result.stdout)

    return (
        outputs["app_security_group_id"]["value"],
        outputs["db_security_group_id"]["value"],
        outputs["isolated_security_group_id"]["value"],
    )


def get_rules(group_ids):
    """Retrieve deployed security group rules from AWS."""

    command = [
        "aws", "ec2", "describe-security-group-rules",
        "--profile", PROFILE,
        "--region", REGION,
        "--filters",
        f"Name=group-id,Values={','.join(group_ids)}",
        "--output", "json",
    ]

    result = subprocess.run(
        command,
        capture_output=True,
        text=True,
        check=True,
    )

    return json.loads(result.stdout)["SecurityGroupRules"]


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
        app_sg, db_sg, isolated_sg = get_security_group_ids()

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
