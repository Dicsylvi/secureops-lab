data "aws_iam_policy_document" "ecr_reader_trust" {
  statement {
    sid     = "AllowAuthorizedLabOperator"
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type = "AWS"
      identifiers = [
        "arn:aws:iam::330986845167:role/managed/AccountFullAccessRole"
      ]
    }
  }
}

resource "aws_iam_role" "ecr_reader" {
  name                 = "secureops-kyverno-ecr-reader"
  description          = "Read-only ECR access for SecureOps Lab image signature verification"
  assume_role_policy   = data.aws_iam_policy_document.ecr_reader_trust.json
  max_session_duration = 3600
}

resource "aws_iam_role_policy" "ecr_reader" {
  name   = "secureops-kyverno-ecr-readonly"
  role   = aws_iam_role.ecr_reader.id
  policy = file("${path.module}/../ecr-reader-policy.json")
}
