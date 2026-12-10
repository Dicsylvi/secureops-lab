variable "aws_region" {
  description = "AWS Region used for SecureOps Lab resources"
  type        = string
  default     = "us-east-2"
}

variable "availability_zones" {
  description = "Availability Zones for the two SecureOps Lab subnet groups"
  type        = list(string)
  default     = ["us-east-2a", "us-east-2b"]

  validation {
    condition     = length(var.availability_zones) == 2 && length(distinct(var.availability_zones)) == 2
    error_message = "Specify two distinct Availability Zones."
  }
}
