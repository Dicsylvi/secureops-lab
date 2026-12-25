# Region for SecureOps Lab AWS resources.
variable "aws_region" {
  description = "AWS region for the ECR reader IAM configuration"
  type        = string
  default     = "us-east-2"
}

# Null defers authentication to the AWS SDK credential chain (e.g. AWS_PROFILE).
variable "aws_profile" {
  description = "Optional named AWS CLI profile; null uses the standard credential chain"
  type        = string
  default     = null
}
