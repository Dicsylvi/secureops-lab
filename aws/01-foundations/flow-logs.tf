
# CloudWatch destination with limited retention
resource "aws_cloudwatch_log_group" "vpc_flow_logs" {
  name              = "/secureops-lab/vpc/flow-logs"
  retention_in_days = 7

  tags = {
    Name = "secureops-vpc-flow-logs"
  }
}

# Trust relationship for the VPC Flow Logs service
data "aws_caller_identity" "current" {}
data "aws_region" "current" {}

data "aws_iam_policy_document" "flow_logs_assume_role" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["vpc-flow-logs.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "aws:SourceAccount"
      values   = [data.aws_caller_identity.current.account_id]
    }

    condition {
      test     = "ArnLike"
      variable = "aws:SourceArn"
      values = [
        "arn:aws:ec2:${data.aws_region.current.region}:${data.aws_caller_identity.current.account_id}:vpc-flow-log/*"
      ]
    }
  }
}


resource "aws_iam_role" "flow_logs" {
  name               = "secureops-vpc-flow-logs-role"
  assume_role_policy = data.aws_iam_policy_document.flow_logs_assume_role.json
}

# Restrict log delivery access to this CloudWatch log group
data "aws_iam_policy_document" "flow_logs_delivery" {
  statement {
    sid = "WriteVpcFlowLogs"

    actions = [
      "logs:CreateLogStream",
      "logs:PutLogEvents",
      "logs:DescribeLogStreams"
    ]

    resources = [
      "${aws_cloudwatch_log_group.vpc_flow_logs.arn}:*"
    ]
  }

  statement {
    sid = "DescribeLogGroups"

    actions = [
      "logs:DescribeLogGroups"
    ]

    resources = ["*"]
  }
}

resource "aws_iam_role_policy" "flow_logs_delivery" {
  name   = "secureops-vpc-flow-logs-delivery"
  role   = aws_iam_role.flow_logs.id
  policy = data.aws_iam_policy_document.flow_logs_delivery.json
}

# Capture all VPC flow traffic
resource "aws_flow_log" "secureops" {
  vpc_id               = aws_vpc.secureops.id
  traffic_type         = "ALL"
  log_destination_type = "cloud-watch-logs"
  log_destination      = aws_cloudwatch_log_group.vpc_flow_logs.arn
  iam_role_arn         = aws_iam_role.flow_logs.arn

  depends_on = [
    aws_iam_role_policy.flow_logs_delivery
  ]

  tags = {
    Name = "secureops-vpc-flow-logs"
  }
}
