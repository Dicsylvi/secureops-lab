terraform {
  required_version = ">= 1.17.0, < 2.0.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region  = "us-east-2"
  profile = "secureops-lab"

  default_tags {
    tags = {
      Project     = "SecureOps-Lab"
      Environment = "Lab"
      ManagedBy   = "Terraform"
    }
  }
}
