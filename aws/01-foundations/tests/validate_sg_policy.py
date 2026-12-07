
#!/usr/bin/env python3

"""Validate SecureOps Lab application and database security group rules."""

import json
import subprocess
import sys

REGION = "us-east-2"
PROFILE = "secureops-lab"

APP_SG = "sg-07c59fa1804fca495"
DB_SG = "sg-0b1e8ada5913ad513"
ISOLATED_SG = "sg-0c3ae3139eeabd2c4"


def get_rules():
    command = [
        "aws", "ec2", "describe-security-group-rules",
        "--profile", PROFILE,
        "--region", REGION,
        "--filters",
        f"Name=group-id,Values={APP_SG},{DB_SG},{ISOLATED_SG}",
        "--output", "json",
    ]

    result = subprocess.run(
        command, capture_output=True, text=True, check=True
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
    expected = {
        (APP_SG, True, "tcp", 5432, 5432, DB_SG, None, None, None),
        (DB_SG, False, "tcp", 5432, 5432, APP_SG, None, None, None),
    }

    try:
        rules = get_rules()
    except (subprocess.CalledProcessError, OSError, ValueError, KeyError) as error:
        print(f"FAIL: Could not retrieve AWS security group rules: {error}")
        sys.exit(1)

    actual = [normalize_rule(rule) for rule in rules]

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
